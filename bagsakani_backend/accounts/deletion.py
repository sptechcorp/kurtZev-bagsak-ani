"""
Account deletion requested by the user (Profile → Settings → Delete account).

The User row itself is kept, emptied of personal data, because orders,
reviews, chats, subscription payments and admin records point at it and
would otherwise be deleted with it (most relations are CASCADE) -- breaking
the other party's history and the financial record. What happens:

Deleted
    name, email, phone, birth date, profile photo, password, Firebase sign-in
    (the Firebase Authentication account is removed), saved addresses, cart,
    location, saved payment methods, notifications, device tokens,
    notification settings, follows, pending email codes.
    Sellers: shop details and photos, extra store locations, the uploaded
    verification document and ID photo; listings are hidden and the shop is
    CLOSED, so it leaves the marketplace.

Kept (transaction, financial and fraud-prevention records)
    orders (items, amounts, dates, status, and the recipient name and address
    used; the phone number, map pin and delivery notes are removed), reviews
    and chat messages (shown as "Deleted user"), subscription requests and
    GCash payment records, the one-time free-trial record for the email,
    seller-verification outcomes and their hashed ID/mobile numbers.

Refused while the user has an order in progress as buyer or seller, and for
staff/admin accounts (handled by the team, not self-service).
"""

import logging
import secrets

from django.db import transaction
from django.db.models import Q
from django.utils import timezone
from rest_framework.exceptions import APIException

from .models import BuyerLocation, EmailVerificationCode, Follow, User

logger = logging.getLogger(__name__)

DELETED_NAME = 'Deleted user'
DELETED_SHOP_NAME = 'Closed shop'

# Statuses an order can still move from.
_FINISHED_ORDER_STATUSES = ('COMPLETED', 'CANCELLED')


class AccountDeletionRefused(APIException):
    status_code = 409

    def __init__(self, message, code):
        super().__init__({'detail': message, 'error_code': code})


def active_order_count(user) -> int:
    """Orders in progress where this user is the buyer or one of the sellers."""
    from orders.models import Order

    seller = getattr(user, 'seller_profile', None)
    involved = Q(user=user)
    if seller is not None:
        involved |= Q(items__seller=seller)
    return (
        Order.objects.filter(involved)
        .exclude(status__in=_FINISHED_ORDER_STATUSES)
        .distinct()
        .count()
    )


def check_can_delete(user, allow_staff=False):
    # A super admin removing a staff account from Admin passes allow_staff;
    # the app's own "delete my account" never does.
    if not allow_staff and (user.is_staff or user.is_superuser or user.role == User.Role.ADMIN):
        raise AccountDeletionRefused(
            'Admin accounts cannot be deleted from the app.', 'ADMIN_ACCOUNT',
        )
    if allow_staff and user.is_superuser and not User.objects.filter(
            is_superuser=True, is_active=True, deleted_at__isnull=True).exclude(pk=user.pk).exists():
        raise AccountDeletionRefused(
            'This is the last super admin, so it cannot be removed.', 'LAST_SUPERADMIN',
        )
    active = active_order_count(user)
    if active:
        raise AccountDeletionRefused(
            f'You have {active} order(s) in progress. Complete or cancel them '
            'before deleting your account.',
            'ACTIVE_ORDERS',
        )
    from reservations.models import PreOrder

    seller = getattr(user, 'seller_profile', None)
    live = PreOrder.objects.filter(status__in=PreOrder.LIVE).filter(
        Q(buyer=user) | Q(product__seller=seller) if seller is not None else Q(buyer=user)
    ).count()
    if live:
        raise AccountDeletionRefused(
            f'You have {live} pre-order deposit(s) waiting for a harvest. Cancel them or wait '
            'for the harvest before deleting your account.',
            'ACTIVE_PREORDERS',
        )
    from escrow.models import Dispute, Refund

    if Refund.objects.filter(buyer=user).exclude(status=Refund.Status.SUCCEEDED).exists():
        raise AccountDeletionRefused(
            'BagsakAni is still sending money back to you. Wait for the refund before deleting your account.',
            'REFUND_PENDING',
        )
    if Dispute.objects.filter(buyer=user, status=Dispute.Status.OPEN).exists():
        raise AccountDeletionRefused(
            'BagsakAni is still checking a problem you reported. Wait for the answer before deleting your account.',
            'OPEN_DISPUTE',
        )


def _delete_file(field):
    if field:
        try:
            field.delete(save=False)
        except Exception as e:  # noqa: BLE001 -- a missing file must not block deletion
            logger.warning('Could not remove a file during account deletion: %s', type(e).__name__)


def delete_account(user, by_superadmin=False):
    """
    Erases the user's personal data as described above. Idempotent for an
    already-deleted account. The Firebase account is removed after the
    database commit; if that fails it is logged, and since the Django user no
    longer carries its UID or email it cannot sign in to this account again.
    """
    from cart.models import Cart
    from notifications.models import DeviceToken, Notification, NotificationPreference
    from orders.models import Order
    from payments.models import PaymentMethod
    from sellers.models import SellerProfile
    from addresses.models import Address
    from subscriptions.buyer_services import cancel_buyer_request
    from subscriptions.services import cancel_pending_requests

    if user.deleted_at is not None:
        return user

    check_can_delete(user, allow_staff=by_superadmin)
    firebase_uid = user.firebase_uid
    old_email = user.email

    with transaction.atomic():
        user = User.objects.select_for_update().get(pk=user.pk)
        if user.deleted_at is not None:
            return user
        check_can_delete(user, allow_staff=by_superadmin)

        # Seller side.
        seller = SellerProfile.objects.filter(user=user).first()
        if seller is not None:
            seller.products.update(is_available=False)
            seller.locations.all().delete()
            for field in (seller.shop_image, seller.banner_image, seller.verification_document):
                _delete_file(field)
            seller.shop_name = DELETED_SHOP_NAME
            seller.owner_name = ''
            seller.phone = ''
            seller.address = ''
            seller.barangay = ''
            seller.latitude = None
            seller.longitude = None
            seller.description = ''
            seller.shop_image = None
            seller.banner_image = None
            seller.operating_days = []
            seller.delivery_notes = ''
            seller.delivery_days = []
            seller.delivery_cutoff_time = None
            seller.delivery_days_note = ''
            seller.id_or_permit_number = ''
            seller.verification_document = None
            seller.status = SellerProfile.Status.CLOSED
            seller.save()
            for verification in user.seller_verifications.all():
                _delete_file(verification.document_image)
                verification.document_image = None
                verification.save(update_fields=['document_image', 'updated_at'])

        # Producer papers (RSBSA / FishR photos and numbers); MAO access ends.
        from producers.services import erase_for_deleted_user
        erase_for_deleted_user(user)

        # Buyer side and account-wide data.
        Address.objects.filter(user=user).delete()
        Cart.objects.filter(user=user).delete()
        BuyerLocation.objects.filter(user=user).delete()
        PaymentMethod.objects.filter(user=user).delete()
        Notification.objects.filter(recipient=user).delete()
        DeviceToken.objects.filter(user=user).delete()
        NotificationPreference.objects.filter(user=user).delete()
        # Market: the buyer profile holds an address; needs and reservations
        # stop, and a need keeps no location. Pre-order money rows stay.
        from market.models import BuyerProfile
        from matching.models import Need
        from matching.services.needs import cancel as cancel_need
        from reservations.models import Hold
        from reservations.services import cancel_hold

        BuyerProfile.objects.filter(user=user).delete()
        for need in Need.objects.filter(buyer=user, status__in=Need.LIVE_STATUSES):
            cancel_need(need, stop_series=True)
        Need.objects.filter(buyer=user).update(address='', latitude=None, longitude=None, notes='')
        for hold in Hold.objects.filter(buyer=user, status__in=[Hold.Status.ACTIVE, Hold.Status.AWAITING_DEPOSIT]):
            cancel_hold(hold)
        # Which phones the account used (abuse signals) is personal data.
        from market.models import DeviceSighting
        DeviceSighting.objects.filter(user=user).delete()
        # Both directions: nobody follows a deleted account, and it follows nobody.
        Follow.objects.filter(Q(follower=user) | Q(following=user)).delete()
        EmailVerificationCode.objects.filter(email__iexact=old_email).delete()
        cancel_pending_requests(user)
        cancel_buyer_request(user)

        # Orders stay as transaction records; contact details beyond the
        # recipient name and address are removed.
        Order.objects.filter(user=user).update(
            recipient_phone='', delivery_latitude=None, delivery_longitude=None, delivery_notes='',
        )

        _delete_file(user.profile_image)
        now = timezone.now()
        user.name = DELETED_NAME
        # Unique, never deliverable (RFC 2606 .invalid), and frees the
        # address for a new sign-up.
        user.email = f'deleted-{user.pk}-{secrets.token_hex(6)}@deleted.invalid'
        user.phone = None
        user.phone_verified = False
        user.phone_verified_at = None
        user.profile_image = None
        user.birth_date = None
        user.firebase_uid = None
        # The Supabase sign-in stays (no service key here); signing in with
        # it again starts a new, empty account, since the email is freed.
        user.supabase_uid = None
        user.set_unusable_password()
        user.is_active = False
        user.is_verified = False
        # A removed staff account keeps no Admin rights.
        user.is_staff = False
        user.is_superuser = False
        user.groups.clear()
        user.sessions_revoked_at = now
        user.deleted_at = now
        user.save()

        if firebase_uid:
            transaction.on_commit(lambda: _remove_firebase_account(firebase_uid))

    logger.info('Account %s deleted at the user\'s request.', user.pk)
    return user


def _remove_firebase_account(uid):
    from .firebase_auth import delete_firebase_user

    delete_firebase_user(uid)


# --- Re-authentication ------------------------------------------------------

# How recently the user must have signed in again for a deletion to proceed.
REAUTH_MAX_AGE_SECONDS = 5 * 60
CONFIRM_WORD = 'DELETE'


class ReauthenticationRequired(APIException):
    """400, not 401: a 401 would make the app treat its own session as expired."""
    status_code = 400

    def __init__(self, detail='Please confirm your password to delete your account.'):
        super().__init__({'detail': detail, 'error_code': 'REAUTH_REQUIRED'})


def check_reauthentication(user, *, id_token=None, password=None, access_token=None):
    """
    Proves the person deleting is the account owner, now: a Supabase access
    token from a sign-in in the last few minutes (accounts linked to
    Supabase), a Firebase ID token
    for this user's Firebase account from a sign-in in the last few minutes,
    or -- for an account not linked to Firebase yet -- its Django password.
    """
    import time

    from config import throttling

    from .firebase_auth import FirebaseAuthUnavailable, InvalidFirebaseToken, verify_firebase_id_token
    from .serializers import FirebaseLoginUnavailable

    if user.supabase_uid:
        from .serializers import SupabaseLoginUnavailable
        from .supabase_auth import (
            InvalidSupabaseToken,
            SupabaseAuthUnavailable,
            signed_in_at,
            verify_supabase_access_token,
        )

        try:
            claims = verify_supabase_access_token(access_token)
        except InvalidSupabaseToken:
            raise ReauthenticationRequired()
        except SupabaseAuthUnavailable:
            raise SupabaseLoginUnavailable()
        if str(claims.get('sub') or '') != user.supabase_uid:
            raise ReauthenticationRequired()
        # A real sign-in in the last few minutes, not a silent token refresh.
        when = signed_in_at(claims)
        if when is None or time.time() - when > REAUTH_MAX_AGE_SECONDS:
            raise ReauthenticationRequired('Please sign in again to confirm.')
        return

    if user.firebase_uid:
        try:
            claims = verify_firebase_id_token(id_token)
        except InvalidFirebaseToken:
            raise ReauthenticationRequired()
        except FirebaseAuthUnavailable:
            raise FirebaseLoginUnavailable()
        if (claims.get('uid') or claims.get('sub')) != user.firebase_uid:
            raise ReauthenticationRequired()
        auth_time = claims.get('auth_time')
        if not isinstance(auth_time, (int, float)) or time.time() - auth_time > REAUTH_MAX_AGE_SECONDS:
            raise ReauthenticationRequired('Please enter your password again to confirm.')
        return

    # Same per-account budget as /api/auth/login/, so this cannot be used to
    # guess passwords faster.
    from rest_framework.exceptions import Throttled

    account = throttling.hash_identifier(user.email.lower())
    allowed, retry_after = throttling.hit('login_account', account)
    if not allowed:
        raise Throttled(wait=retry_after)
    if not password or not user.check_password(password):
        raise ReauthenticationRequired('That password is not correct.')
    throttling.reset('login_account', account)
