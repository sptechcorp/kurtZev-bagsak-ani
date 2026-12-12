"""
Who may touch BagsakAni's money (owner 2026-12-10).

BagsakAni and SmartPath Tech are different owners. SmartPath staff help run
BagsakAni through the "SmartPath support" group: they can look at
everything in Admin and help with farmers, buyers, products and orders, but
they never move or settle money and never change who has which rights.

The one exception (owner 2026-12-10): SmartPath support confirms or rejects
the farmers' SmartPath Delivery subscription payments, which go to
SmartPath's own account (can_confirm_payment); BagsakAni staff only look at
those.

Money here means: confirming or rejecting a payment, refunds and disputes,
releasing escrow, statements and payouts, deposits, subscriptions and seats,
fees and the account buyers pay into, and the Seller Agreement.

A super admin (Django superuser) is never "support", whatever groups the
account is in, so the owners can never lock themselves out.
"""
from rest_framework.permissions import SAFE_METHODS

SUPPORT_GROUP = 'SmartPath support'
FINANCE_GROUP = 'Finance & Payments'
CARE_GROUP = 'Customer Care'
ONBOARDING_GROUP = 'Farmer Onboarding & Catalog'

# Display metadata (used for the Admin header badge & People/Roles helper).
ROLE_LABELS = (
    ('SUPERADMIN', 'Super Admin (Owner)'),
    (FINANCE_GROUP, 'Finance & Payments'),
    (CARE_GROUP, 'Customer Care'),
    (ONBOARDING_GROUP, 'Farmer Onboarding & Catalog'),
    (SUPPORT_GROUP, 'IT / SmartPath Support'),
)


def role_label(user):
    """Human-readable role badge shown in the BagsakAni Admin header."""
    if not getattr(user, 'is_authenticated', False):
        return ''
    if getattr(user, 'is_superuser', False):
        return 'Super Admin'
    names = set(user.groups.values_list('name', flat=True))
    if SUPPORT_GROUP in names:
        return 'IT / SmartPath Support'
    for group_name, label in ROLE_LABELS[1:]:
        if group_name in names:
            return label
    # Town agriculture office (MAO / PAO)
    try:
        from producers.models import OfficeStaff
        office = OfficeStaff.objects.filter(user=user, is_active=True).select_related('municipality').first()
        if office:
            town = office.municipality.name if office.municipality else 'Province'
            return f'{office.get_level_display()} ({town})'
    except Exception:
        pass
    if getattr(user, 'is_staff', False):
        return 'BagsakAni Staff'
    return ''


def is_support(user):
    if not getattr(user, 'is_authenticated', False) or user.is_superuser:
        return False
    return user.groups.filter(name=SUPPORT_GROUP).exists()


def can_handle_money(user):
    """
    BagsakAni's own money admins: super admin, Finance & Payments group, or
    legacy ungrouped staff/ADMIN accounts (never SmartPath support, Customer Care,
    or Farmer Onboarding).
    """
    if not getattr(user, 'is_authenticated', False):
        return False
    if user.is_superuser:
        return True
    if is_support(user):
        return False
    names = set(user.groups.values_list('name', flat=True))
    if FINANCE_GROUP in names:
        return True
    if CARE_GROUP in names or ONBOARDING_GROUP in names:
        return False
    return bool(getattr(user, 'is_admin_user', False))


def is_smartpath_seat_payment(payment):
    """A SmartPath Delivery subscription payment sent to SmartPath's own account."""
    return (getattr(payment, 'purpose', '') == 'SEAT'
            and (getattr(payment, 'details', None) or {}).get('paid_to') == 'smartpath')


def can_confirm_payment(user, payment):
    """
    Who may confirm a pay-to-account payment or send its receipt back
    (owner 2026-12-10). SmartPath support has exactly one money right: the
    farmers' SmartPath Delivery subscription payments made to SmartPath's own
    account. BagsakAni's payment staff confirm everything else and only look
    at those. A super admin may do either.
    """
    if not getattr(user, 'is_authenticated', False):
        return False
    if user.is_superuser:
        return True
    if is_smartpath_seat_payment(payment):
        return is_support(user)
    return can_handle_money(user)


def refuse_money_write(request):
    """For staff APIs: True when this request writes money and the user may not."""
    return request.method not in SAFE_METHODS and not can_handle_money(request.user)


SUPPORT_SAYS = 'SmartPath support can look but not move money. Ask a BagsakAni admin.'


class MoneyAdminMixin:
    """
    Put first in the bases of every ModelAdmin that holds money. SmartPath
    support may open the pages (with view permission) but cannot add, change
    or delete rows, and sees no actions except exports.
    """

    def _support(self, request):
        return is_support(request.user)

    def has_add_permission(self, request, *args, **kwargs):
        return False if self._support(request) else super().has_add_permission(request, *args, **kwargs)

    def has_change_permission(self, request, obj=None):
        return False if self._support(request) else super().has_change_permission(request, obj)

    def has_delete_permission(self, request, obj=None):
        return False if self._support(request) else super().has_delete_permission(request, obj)

    def get_actions(self, request):
        actions = super().get_actions(request)
        if self._support(request):
            actions = {name: a for name, a in actions.items() if name.startswith('export')}
        return actions


class LedgerAdminMixin:
    """Money records are never deleted or typed over, by anyone (the owner
    included): money moves only through the admin actions and services, which
    log who did it; a mistake is corrected by a new entry, so the trail always
    adds up. Only the fields in `ledger_editable` (a staff note) stay editable;
    `ledger_editable = None` keeps the admin's own readonly_fields."""

    ledger_editable = ('note', 'staff_note')

    def has_delete_permission(self, request, obj=None):
        return False

    def has_add_permission(self, request, *args):
        return False

    def get_readonly_fields(self, request, obj=None):
        if self.ledger_editable is None:
            return super().get_readonly_fields(request, obj)
        names = [f.name for f in self.model._meta.fields if f.name not in self.ledger_editable]
        extra = [f for f in super().get_readonly_fields(request, obj) if f not in names]
        return names + extra

    def get_actions(self, request):
        actions = super().get_actions(request)
        actions.pop('delete_selected', None)
        return actions


# ---------------------------------------------------------------------------
# Staff roles page (Admin > People > Staff & roles)
# ---------------------------------------------------------------------------

# One role per staff member, picked from a short list instead of ticking
# Django groups and permissions by hand. Keys are stable (forms, tests).
STAFF_ROLES = (
    ('finance', FINANCE_GROUP, 'Finance & Payments',
     'Confirms payments, refunds, farmer statements and payouts, and the SmartPath bill.'),
    ('care', CARE_GROUP, 'Customer Care',
     'Helps buyers and farmers: orders, stuck deliveries, disputes, chat and scam alerts. Never moves money.'),
    ('onboarding', ONBOARDING_GROUP, 'Farmer Onboarding & Catalog',
     'Approves farmers and their papers, and keeps products, categories and prices tidy.'),
    ('support', SUPPORT_GROUP, 'IT / SmartPath Support',
     'SmartPath staff: can look at everything and help people, never moves money or changes anyone\'s rights. '
     'Also set from the server setting BAGSAKANI_SUPPORT_EMAILS on every deploy.'),
)
ROLE_GROUPS = tuple(group for _key, group, _label, _desc in STAFF_ROLES)


class RoleChangeRefused(Exception):
    pass


def can_manage_roles(user):
    """Only a super admin gives or removes staff roles. SmartPath support and
    every other group can look, never change who has which rights."""
    return bool(getattr(user, 'is_authenticated', False) and user.is_superuser and user.is_active)


def staff_role_key(user):
    """The one staff role key this account has ('' for none)."""
    names = set(user.groups.values_list('name', flat=True))
    for key, group, _label, _desc in STAFF_ROLES:
        if group in names:
            return key
    return ''


def set_staff_role(by, user, key):
    """
    Give `user` exactly one staff role (or none, with key ''). Only a super
    admin may do it, never on their own account or on another super admin
    (super admin is changed on the account page). Returns the new label.
    """
    from django.contrib.auth.models import Group

    if not can_manage_roles(by):
        raise RoleChangeRefused('Only a super admin can give or remove staff roles.')
    if user.pk == by.pk:
        raise RoleChangeRefused('You cannot change your own role.')
    if user.is_superuser:
        raise RoleChangeRefused('This person is a super admin. Change that on their account page first.')
    roles = {k: (g, label) for k, g, label, _d in STAFF_ROLES}
    if key and key not in roles:
        raise RoleChangeRefused('Choose one of the roles in the list.')
    if key and not user.is_active:
        raise RoleChangeRefused('This account is switched off. Switch it on before giving it a role.')

    user.groups.remove(*Group.objects.filter(name__in=ROLE_GROUPS))
    if key:
        group, label = roles[key]
        user.groups.add(Group.objects.get_or_create(name=group)[0])
        if not user.is_staff:
            user.is_staff = True
            user.save(update_fields=['is_staff'])
        return label
    # No role left: no Admin access, unless another staff group still needs it.
    if user.is_staff and not user.groups.exists():
        user.is_staff = False
        user.save(update_fields=['is_staff'])
    return 'No staff role'
