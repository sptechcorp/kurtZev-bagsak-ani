import logging
from decimal import Decimal

from django.db import IntegrityError, transaction
from django.utils import timezone
from django.utils.dateparse import parse_datetime

from . import client
from .models import DeliveryBooking, WebhookReceipt

logger = logging.getLogger(__name__)


class BookingError(Exception):
    def __init__(self, message, status=409):
        super().__init__(message)
        self.message = message
        self.status = status


def requester_id(seller):
    return f'bagsakani-user-{seller.user_id}'


def group_ref(seller):
    return f'bagsakani-farmer:{seller.pk}'


def _seller_items(order, seller):
    return list(order.items.filter(seller=seller).select_related('product__commodity'))


def _package(items):
    weight = Decimal('0')
    cold = live = False
    names = []
    for item in items:
        commodity = getattr(item.product, 'commodity', None) if item.product_id else None
        names.append(f'{item.quantity:g} {item.unit} {item.product_name}')
        if commodity is not None:
            kg = commodity.to_kg(item.quantity, (item.unit or '').strip().lower())
            if kg is not None:
                weight += Decimal(str(kg))
            cold = cold or commodity.needs_cold_chain
            live = live or commodity.sale_rule == 'LIVE_ONLY'
    if weight > 100:
        vehicle = 'car'
    elif weight > 20:
        vehicle = 'tricycle'
    else:
        vehicle = 'motorcycle'
    size = 'small' if weight <= 5 else 'medium' if weight <= 20 else 'large' if weight <= 50 else 'xl'
    return {
        'package_description': '; '.join(names)[:250],
        'package_weight_kg': float(weight) if weight else None,
        'package_size': size,
        'vehicle_class': vehicle,
        'return_trip_eligible': any(
            getattr(getattr(i.product, 'category', None), 'name', '').lower().startswith('farm input')
            for i in items if i.product_id
        ),
        # BagsakAni Delivery rules: fish needs a cold box, live animals a cleared vehicle.
        'requirements': {'cold_box': cold, 'live_animals': live},
    }


def _base_body(order, seller, items):
    from orders.models import Order

    subtotal = sum((i.price * i.quantity for i in items), Decimal('0'))
    single_seller = order.items.exclude(seller=seller).count() == 0
    cod = Decimal('0')
    if order.payment_method == Order.PaymentMethod.COD:
        own = next((c for c in (order.delivery_choices or []) if c.get('seller_id') == seller.pk), None)
        if own is not None:
            # Per-farm checkout: this farm's own delivery fee only.
            cod = subtotal + Decimal(str(own.get('fee') or '0'))
        else:
            cod = subtotal + (order.shipping_fee if single_seller else Decimal('0'))
        # The cash is what her order says: this farm's part of the member /
        # Senior discount comes off and of the buyer fee goes on (the rider
        # took the full goods price from a Senior before, 2026-12-10 run).
        goods = order.subtotal or Decimal('0')
        share = (subtotal / goods) if goods > 0 else Decimal('1')
        cents = Decimal('0.01')
        cod -= ((order.member_discount_amount or Decimal('0')) * share).quantize(cents)
        cod += ((order.buyer_platform_fee or Decimal('0')) * share).quantize(cents)
        # A reservation / pre-order deposit BagsakAni holds is not collected again.
        escrow = getattr(order, 'escrow', None) if hasattr(order, 'escrow') else None
        if escrow is not None and single_seller:
            cod = max(Decimal('0'), cod - escrow.deposit_applied)
    body = {
        'requested_by': requester_id(seller),
        'pickup_name': seller.shop_name, 'pickup_phone': seller.phone or '',
        'pickup_address': seller.address or seller.shop_name,
        'pickup_lat': float(seller.latitude) if seller.latitude is not None else None,
        'pickup_lng': float(seller.longitude) if seller.longitude is not None else None,
        'dropoff_name': order.recipient_name or order.user.name,
        'dropoff_phone': order.recipient_phone or '',
        'dropoff_address': order.delivery_address,
        'dropoff_lat': float(order.delivery_latitude) if order.delivery_latitude is not None else None,
        'dropoff_lng': float(order.delivery_longitude) if order.delivery_longitude is not None else None,
        'dropoff_notes': order.delivery_notes or '',
        'package_value': float(subtotal),
        'cod_amount': float(cod),
        'fee_payment': 'online' if order.payment_method == Order.PaymentMethod.ONLINE else 'cash',
        'require_pin': True,
        'external_reference': f'{order.order_number}:{seller.pk}',
    }
    body.update(_package(items))
    return body


def _trip_package(kg):
    kg = float(kg or 0)
    vehicle = 'car' if kg > 100 else 'tricycle' if kg > 20 else 'motorcycle'
    size = 'small' if kg <= 5 else 'medium' if kg <= 20 else 'large' if kg <= 50 else 'xl'
    out = {'package_size': size, 'vehicle_class': vehicle}
    if kg > 0:
        out['package_weight_kg'] = round(kg, 2)
    return out


def _money(value):
    try:
        v = Decimal(str(value)).quantize(Decimal('0.01'))
    except Exception:  # noqa: BLE001 -- a missing or odd price is "no price"
        return None
    return v if v > 0 else None


def delivered_by(data, own_rider_id=None):
    """
    Who Delivery routed this farm's trip to (owner 2026-12-10: Delivery
    decides): the farmer himself (own-vehicle seat) or the nearest SmartPath
    Women group covering the farm. Returns {kind: farmer|group|rider, name}.
    """
    # Delivery's partner API: handled_by {kind: group|own_vehicle|smartpath, name, app}.
    raw = data.get('handled_by') or data.get('delivered_by') or {}
    if isinstance(raw, str):
        raw = {'kind': raw}
    kind = str(raw.get('kind') or raw.get('type') or '').lower()
    name = str(raw.get('name') or raw.get('group_name') or '')[:80]
    if kind in ('farmer', 'own', 'own_vehicle', 'self', 'self_delivery'):
        return {'kind': 'farmer', 'name': ''}
    if kind in ('group', 'women_group', 'women'):
        return {'kind': 'group', 'name': name}
    if own_rider_id:
        return {'kind': 'farmer', 'name': ''}
    return {'kind': 'rider', 'name': name}


QUOTE_CACHE_SECONDS = 120


def trip_quote(seller, lat, lng, kg=0):
    """
    The price of one farm's goods from the farmer's pickup pin to the buyer's
    pin, computed by BagsakAni Delivery (owner 2026-12-10: every trip has its
    computed price; nothing is ever free except picking it up yourself).

    Returns {available, reason, fee (as soon as possible), day: {fee, slots} |
    None, own_rider_id, km, delivered_by}. A price of 0 or none is "no price",
    never free. Delivery decides who goes (the farmer with his own-vehicle
    seat, else the nearest Women group covering the farm); when nobody can,
    it answers delivery_possible: false and the farm is pick up only.

    Cached two minutes per farm, pin and weight: checkout asks again on every
    change of the cart, and Delivery should not be asked the same thing twice.
    """
    from django.core.cache import cache

    out = {'available': False, 'reason': '', 'fee': None, 'day': None, 'own_rider_id': None, 'km': None,
           'delivered_by': None}
    if not client.is_configured():
        out['reason'] = 'delivery_off'
        return out
    if None in (seller.latitude, seller.longitude):
        out['reason'] = 'farm_not_pinned'
        return out
    if lat in (None, '') or lng in (None, ''):
        out['reason'] = 'no_pin'
        return out
    key = f'spd-trip:{seller.pk}:{float(lat):.5f}:{float(lng):.5f}:{round(float(kg or 0), 1)}'
    hit = cache.get(key)
    if hit is not None:
        return dict(hit)
    body = {'requested_by': requester_id(seller),
            'pickup_lat': float(seller.latitude), 'pickup_lng': float(seller.longitude),
            'dropoff_lat': float(lat), 'dropoff_lng': float(lng), **_trip_package(kg)}
    try:
        try:
            data = client.quote(body)
        except client.DeliveryError as exc:
            if exc.status not in (403, 404):
                raise
            # A farm not registered yet: register it once, then price it.
            ensure_requester(seller)
            data = client.quote(body)
    except client.DeliveryUnavailable:
        out['reason'] = 'delivery_off'
        return out
    except client.DeliveryError as exc:
        if exc.status >= 500:
            out['reason'] = 'delivery_off'
        else:
            out['reason'] = 'too_far' if str(exc.message).lower().startswith('too far') else 'no_rider'
        out['message'] = exc.message
        return out
    if data.get('delivery_possible') is False:
        # Delivery answers a sentence ("No delivery group serves this pickup
        # point yet, ..."), not a code: the code is ours, the sentence is shown.
        out['reason'] = 'no_rider'
        out['message'] = str(data.get('reason') or data.get('message') or '')[:200]
        cache.set(key, out, QUOTE_CACHE_SECONDS)
        return out
    fee = _money(data.get('quoted_fare'))
    if fee is None:
        out['reason'] = 'no_price'
        return out
    out.update(available=True, fee=fee, km=data.get('distance_km'))
    day = data.get('delivery_day') or None
    if day:
        day_fee = _money(day.get('fare'))
        slots = [sl for sl in (day.get('slots') or []) if sl.get('open')]
        if day_fee is not None and slots:
            out['day'] = {'fee': day_fee, 'slots': slots}
    own = [r for r in (data.get('riders') or []) if r.get('own') or r.get('is_own_rider')]
    if own:
        out['own_rider_id'] = own[0].get('rider_id')
    out['delivered_by'] = delivered_by(data, out['own_rider_id'])
    cache.set(key, out, QUOTE_CACHE_SECONDS)
    return out


def own_vehicle_seat(seller):
    """The farmer's active own-vehicle seat, or None."""
    from market.models import DeliverySeatSubscription

    now = timezone.now()
    return (DeliverySeatSubscription.objects
            .filter(kind=DeliverySeatSubscription.SeatKind.FARMER_OWN_VEHICLE, seller=seller,
                    is_active=True, starts_at__lte=now, ends_at__gte=now)
            .order_by('-ends_at').first())


def ensure_requester(seller):
    """
    Registers (or updates) the farm in BagsakAni Delivery. Riders cannot sign
    up on their own (owner 2026-12-10): a farmer's own-vehicle seat is what
    makes him the rider of his own farm, so the seat goes with it. Delivery
    then routes this farm's jobs to him while the seat runs.
    """
    seat = own_vehicle_seat(seller)
    return client.register_requester({
        'external_id': requester_id(seller), 'name': seller.owner_name or seller.shop_name,
        'role': 'farmer', 'phone': seller.phone or '', 'group_ref': group_ref(seller),
        'group_name': seller.shop_name,
        'pickup_lat': float(seller.latitude) if seller.latitude is not None else None,
        'pickup_lng': float(seller.longitude) if seller.longitude is not None else None,
        'pickup_address': seller.address or '',
        # Partner API (migration 34): true while the seat runs = one rider, the seller.
        'own_vehicle_seat': seat is not None,
    })


def sync_seat(seller_id):
    """After a seat starts or ends: tell Delivery (never raises; checkout asks again anyway)."""
    from sellers.models import SellerProfile

    seller = SellerProfile.objects.filter(pk=seller_id).first()
    if seller is None or not client.is_configured():
        return False
    try:
        ensure_requester(seller)
        return True
    except Exception as exc:  # noqa: BLE001
        logger.warning('could not send the own-vehicle seat of farm %s to Delivery: %s', seller_id, exc)
        return False


def rider_invite_for(seller):
    """
    Riders cannot sign up on their own: the own-vehicle seat gives the farmer
    one invite code for the BagsakAni Rider app (he is the seat's rider).
    """
    if own_vehicle_seat(seller) is None:
        raise BookingError('A rider code comes with an own-vehicle seat.', status=403)
    try:
        ensure_requester(seller)
        data = client.invite_rider({'requested_by': requester_id(seller), 'for': 'own_vehicle',
                                    'name': seller.owner_name or seller.shop_name, 'phone': seller.phone or ''})
    except client.DeliveryUnavailable as exc:
        raise BookingError(exc.message, status=503)
    except client.DeliveryError as exc:
        raise BookingError(exc.message, status=exc.status if exc.status < 500 else 502)
    return {'code': str(data.get('code') or ''), 'expires_at': data.get('expires_at')}


def login_link_for(seller):
    """'Open my deliveries': a one-time link to the Delivery website, own-vehicle seat only."""
    if own_vehicle_seat(seller) is None:
        raise BookingError('Open my deliveries is for farmers with an own-vehicle seat.', status=403)
    try:
        ensure_requester(seller)
        data = client.login_link(requester_id(seller), apps=['bagsakani'])
    except client.DeliveryUnavailable as exc:
        raise BookingError(exc.message, status=503)
    except client.DeliveryError as exc:
        raise BookingError(exc.message, status=exc.status if exc.status < 500 else 502)
    url = str(data.get('url') or '')
    if not url.startswith('https://') and not url.startswith('http://'):
        raise BookingError('Delivery did not send a sign-in link. Try again.', status=502)
    return {'url': url, 'expires_at': data.get('expires_at')}


def _check_order(order, seller):
    from orders.models import Order

    if order.transaction_method != Order.TransactionMethod.DELIVERY:
        raise BookingError('This order is not for delivery.')
    own = next((c for c in (order.delivery_choices or []) if c.get('seller_id') == seller.pk), None)
    if own is not None and own.get('method') == 'group':
        raise BookingError(f"Bring these goods to {own.get('bring_to') or 'the Katahum pickup place'} "
                           "before the delivery day; the group's rider takes them to the buyer.")
    if own is not None and own.get('method') == 'pickup':
        raise BookingError('The buyer picks this up from your farm.')
    if order.status in (Order.Status.CANCELLED, Order.Status.COMPLETED):
        raise BookingError('This order is already finished.')
    if not order.has_delivery_location:
        raise BookingError('The buyer has not pinned the delivery place yet.')
    items = _seller_items(order, seller)
    if not items:
        raise BookingError('Not found.', status=404)
    return items


def quote_for(order, seller, mode):
    items = _check_order(order, seller)
    ensure_requester(seller)
    body = _base_body(order, seller, items)
    data = client.quote(body)
    quoted, delivery_fare, service_fee = client.parse_fare_split(data)
    if quoted is not None:
        data['quoted_fare'] = str(quoted)
        data['delivery_fare'] = str(delivery_fare)
        data['service_fee'] = str(service_fee)
    riders = data.get('riders') or []
    own = [r for r in riders if r.get('own') or r.get('is_own_rider')]
    data['own_riders'] = own
    data['mode'] = mode
    if mode == DeliveryBooking.Mode.OWN_VEHICLE:
        # Shown in pesos before booking. The fee on the sale is separate.
        from market import own_vehicle

        fee_rate = own_vehicle.rate()
        data['own_vehicle_fee_rate'] = str(fee_rate)
        data['own_vehicle_fee'] = str(own_vehicle.fee(data.get('quoted_fare'), fee_rate))
    return data


def book_for(order, seller, mode):
    if mode not in DeliveryBooking.Mode.values:
        raise BookingError('Choose own vehicle or a BagsakAni rider.', status=400)
    existing = DeliveryBooking.objects.filter(order=order, seller=seller).exclude(
        status__in=['cancelled', 'unavailable', 'failed']).first()
    if existing is not None:
        return existing, False
    items = _check_order(order, seller)
    ensure_requester(seller)
    body = _base_body(order, seller, items)
    body['idempotency_key'] = f'bagsakani:{order.pk}:{seller.pk}:{DeliveryBooking.objects.filter(order=order, seller=seller).count()}'
    if mode == DeliveryBooking.Mode.OWN_VEHICLE:
        q = client.quote(body)
        own = [r for r in (q.get('riders') or []) if r.get('own') or r.get('is_own_rider')]
        if not own:
            raise BookingError('Register your own vehicle in the BagsakAni Rider app first, '
                               'or choose a BagsakAni rider.')
        body['rider_id'] = own[0]['rider_id']
        body['self_delivery'] = True
    data = client.book(body)
    fee_rate = None
    if mode == DeliveryBooking.Mode.OWN_VEHICLE:
        from market import own_vehicle

        fee_rate = own_vehicle.rate()
    quoted, delivery_fare, service_fee = client.parse_fare_split(data)
    booking = DeliveryBooking(
        order=order, seller=seller, mode=mode, delivery_id=data.get('delivery_id') or data.get('id'),
        status=data.get('status') or 'requested', tracking_url=data.get('tracking_url') or '',
        quoted_fare=quoted,
        delivery_fare=delivery_fare,
        service_fee=service_fee,
        fee_payment=body['fee_payment'],
        delivery_pin=str(((data.get('proof') or {}).get('delivery_pin')) or '')[:8],
        own_vehicle_fee_rate=fee_rate,
    )
    _set_own_vehicle_fee(booking)
    booking.save()
    return booking, True


def _set_own_vehicle_fee(booking):
    """Own vehicle: the fee follows the final fare (or the quote), at the rate frozen at booking."""
    if booking.mode != DeliveryBooking.Mode.OWN_VEHICLE or booking.own_vehicle_fee_rate is None:
        return
    from market import own_vehicle

    fare = booking.fare_amount if booking.fare_amount is not None else booking.quoted_fare
    booking.own_vehicle_fee_amount = own_vehicle.fee(fare, booking.own_vehicle_fee_rate)


def cancel_for(booking, reason):
    if not booking.is_live:
        raise BookingError('This delivery is already finished.')
    if booking.status in ('picked_up',):
        raise BookingError('The rider already has the goods; it cannot be cancelled now.')
    client.cancel(booking.delivery_id, reason or 'Cancelled in BagsakAni')
    booking.status = 'cancelled'
    booking.save(update_fields=['status', 'updated_at'])
    return booking


def apply_event(event, notification_id=None):
    """
    Applies one webhook push. Duplicate notification ids are ignored; a
    status never moves backwards (pushes can arrive out of order).
    Returns 'ok', 'duplicate' or 'ignored'.
    """
    from orders.models import Order

    kind = event.get('event', '')
    if notification_id:
        try:
            with transaction.atomic():
                WebhookReceipt.objects.create(notification_id=str(notification_id)[:80], event=kind[:40],
                                              delivery_id=event.get('delivery_id'))
        except IntegrityError:
            return 'duplicate'
    if kind != 'delivery.status_changed':
        return 'ignored'
    with transaction.atomic():
        booking = DeliveryBooking.objects.select_for_update().filter(delivery_id=event.get('delivery_id')).first()
        if booking is None:
            return 'ignored'
        new = event.get('status') or ''
        if DeliveryBooking.RANK.get(new, 0) < DeliveryBooking.RANK.get(booking.status, 0):
            return 'ignored'
        if booking.status in DeliveryBooking.FINAL and new != booking.status:
            return 'ignored'
        prev_status, prev_hold = booking.status, booking.hold
        if event.get('confirm_by'):
            booking.confirm_by = parse_datetime(event['confirm_by']) or booking.confirm_by
        booking.status = new
        booking.rider = event.get('rider') or booking.rider
        ev_quoted, ev_delivery_fare, ev_service_fee = client.parse_fare_split(event)
        if ev_quoted is not None:
            booking.quoted_fare = ev_quoted
        if event.get('delivery_fare') is not None or (isinstance(event.get('money'), dict) and event['money'].get('delivery_fare') is not None):
            booking.delivery_fare = ev_delivery_fare
        if event.get('service_fee') is not None or (isinstance(event.get('money'), dict) and event['money'].get('service_fee') is not None):
            booking.service_fee = ev_service_fee
        if event.get('fare_amount') is not None:
            booking.fare_amount = Decimal(str(event['fare_amount']))
        _set_own_vehicle_fee(booking)
        booking.failure_reason = (event.get('failure_reason') or event.get('cancellation_reason')
                                  or event.get('unavailable_reason') or '')[:255]
        booking.last_event_at = parse_datetime(event.get('occurred_at') or '') or timezone.now()
        if new in ('delivered', 'failed') and booking.finished_at is None:
            booking.finished_at = booking.last_event_at
        booking.save()
        order = Order.objects.select_for_update().get(pk=booking.order_id)
        if new in ('picked_up', 'delivered') and order.status == Order.Status.TO_SHIP:
            order.status = Order.Status.TO_RECEIVE
            order.save(update_fields=['status', 'updated_at'])
        if new == 'delivered':
            # The complaint window (and the farmer's payout clock) starts at hand-over.
            from escrow.services import goods_arrived

            goods_arrived(order, booking.last_event_at)
            from market import own_vehicle

            own_vehicle.charge(booking)
    if booking.confirm_first:
        _apply_confirm_first(booking, event, new, prev_status, prev_hold)
    if new == 'failed' and not (booking.confirm_first and not _is_buyer_fault(booking)):
        _buyer_no_show(booking)
    if new in ('failed', 'cancelled', 'unavailable'):
        try:
            from notifications.services import NotificationService

            NotificationService.send_notification(
                recipient=booking.seller.user, title='Delivery did not go through',
                message=f'Delivery for order {booking.order.order_number}: {new}. {booking.failure_reason}'.strip(),
                related_order=booking.order, event_id=f'delivery-{booking.delivery_id}-{new}',
            )
        except Exception:
            logger.exception('delivery notification failed')
    return 'ok'


def _is_buyer_fault(booking):
    from market import noshow

    return noshow.is_buyer_no_show_reason(booking.failure_reason)


RIDER_WORDS = {'accepted': 'a rider took the job', 'at_pickup': 'the rider is at the farm',
               'picked_up': 'the rider has the goods', 'delivered': 'delivered',
               'failed': 'the delivery did not go through', 'cancelled': 'the delivery was cancelled',
               'unavailable': 'no delivery'}


def _apply_confirm_first(booking, event, new, prev_status, prev_hold):
    """Hold changes and endings of a confirm-first job (docs CONFIRM_FIRST.md)."""
    from . import flow

    has_hold = 'hold' in event
    hold = event.get('hold')
    reason = booking.failure_reason or ''
    if new != prev_status and new in RIDER_WORDS and new not in ('unavailable', 'cancelled', 'failed'):
        flow.log(booking.order, f'rider_{new}', f'{booking.seller.shop_name}: {RIDER_WORDS[new]}.',
                 label=flow.DELIVERY_LABEL, seller=booking.seller_id, delivery_id=booking.delivery_id)
    if new in ('unavailable', 'cancelled'):
        if prev_status != new:
            flow.on_ended(booking.pk, new, reason or ('No rider is free for this delivery.'
                                                      if new == 'unavailable' else 'Cancelled.'))
        return
    if new == 'failed':
        if prev_status != new and not _is_buyer_fault(booking):
            # Not her fault: the delivery fee comes back, the goods wait for pick up.
            flow.on_ended(booking.pk, 'failed', reason or 'The rider could not deliver it.')
        return
    if has_hold and prev_hold == 'coordinator' and hold == 'payment':
        flow.on_confirmed(booking.pk, event)
    elif has_hold and prev_hold == 'payment' and hold is None:
        flow.on_released(booking.pk)


def _buyer_no_show(booking):
    """
    The rider could not hand it over because of the buyer (not reachable,
    refused, fake address): a no-show. The goods go back to the farmer, the
    no-show fee comes from what was paid (rider: the delivery fee for the
    wasted trip). If another farmer's part of the same order was already
    delivered, only the no-show is counted; staff settle the money.
    """
    from market import noshow, trust
    from market.models import NoShowEvent

    if not noshow.is_buyer_no_show_reason(booking.failure_reason):
        return None
    order = booking.order
    key = f'delivery:{booking.delivery_id or booking.pk}:failed'
    note = f'Delivery failed: {booking.failure_reason}'[:255]
    if DeliveryBooking.objects.filter(order=order, status='delivered').exclude(pk=booking.pk).exists():
        return trust.record_no_show(order.user, NoShowEvent.Kind.DELIVERY_FAILED, key, order=order, note=note)
    try:
        return noshow.order_no_show(order, NoShowEvent.Kind.DELIVERY_FAILED, key, note=note, rider_trip=True)
    except noshow.NoShowError:
        return None


# ---------------------------------------------------------------------------
# Goods photos (rider's photo at pickup and at hand-over)
# ---------------------------------------------------------------------------

# No photo can exist before the rider reaches the farm.
NO_PHOTOS_YET = ('requested', 'accepted', 'unavailable')
PHOTO_CACHE_MARGIN = 120  # seconds: a cached link is dropped this long before it expires


def _photo(raw):
    if not isinstance(raw, dict) or not raw.get('url'):
        return None
    return {'url': str(raw['url']), 'at': raw.get('at')}


def goods_photos_for(booking, now=None):
    """
    The two goods photos of one booking: {pickup, handover, expires_at, available}.
    Signed links are cached only while they stay valid (minus a margin), never past
    their expiry, so the app never gets a dead link from us.
    """
    from datetime import timedelta

    from django.core.cache import cache
    from django.utils import timezone

    empty = {'pickup': None, 'handover': None, 'expires_at': None, 'available': True}
    if not booking.delivery_id or booking.status in NO_PHOTOS_YET:
        return empty
    key = f'delivery:goods-photos:{booking.delivery_id}'
    hit = cache.get(key)
    if hit is not None:
        return hit
    try:
        data = client.goods_photos(booking.delivery_id)
    except (client.DeliveryUnavailable, client.DeliveryError):
        return dict(empty, available=False)
    now = now or timezone.now()
    try:
        expires_in = int(data.get('expires_in') or 0)
    except (TypeError, ValueError):
        expires_in = 0
    out = {
        'pickup': _photo(data.get('pickup')),
        'handover': _photo(data.get('handover')),
        'expires_at': (now + timedelta(seconds=expires_in)).isoformat() if expires_in else None,
        'available': True,
    }
    keep = expires_in - PHOTO_CACHE_MARGIN
    # Cache only a complete answer: a missing photo may be taken any minute.
    if keep > 0 and out['pickup'] and out['handover']:
        cache.set(key, out, timeout=keep)
    return out
