"""
SmartPath Women link (owner 2026-12-09).

A buyer proves she is a SmartPath Women member by typing a one-time code
from the Women app (Me > Link BagsakAni). Never by email: an email match is
not proof. Women then tells us, on every check:

- whether she is still an active member, her level (basic / bastante /
  galante) and whether a senior or PWD ID is verified, for the member
  discount (market.women_membership);
- whether her group delivers to her pin (road km from the group's pickup
  place: free to 7 km, P10 a started km after, none over 20 km), how heavy
  one delivery can be, and which delivery days still have room.

Group-delivery orders are sent to Women (`order`); finished member purchases
are reported for the 2% WoWFund share (`purchase`), and refunds voided.
Contract: smartpath-women/docs/BAGSAKANI_LINK.md.
Settings: WOMEN_BAGSAKANI_URL (the `bagsakani` edge function URL) and
WOMEN_BAGSAKANI_KEY (server secret; the owner sets it).
"""
import logging
from datetime import timedelta
from decimal import Decimal

import requests
from django.conf import settings
from django.core.cache import cache
from django.utils import timezone

logger = logging.getLogger(__name__)

STATUS_TTL = 600  # seconds a member check is reused for prices


class WomenUnavailable(Exception):
    """The link is not configured or Women is not answering."""


class WomenRefused(Exception):
    def __init__(self, message, status=409, data=None):
        super().__init__(message)
        self.message = message
        self.status = status
        self.data = data or {}


def _cfg():
    return ((getattr(settings, 'WOMEN_BAGSAKANI_URL', '') or '').rstrip('/'),
            getattr(settings, 'WOMEN_BAGSAKANI_KEY', '') or '')


def is_configured():
    url, key = _cfg()
    return bool(url and key)


def call(action, **body):
    url, key = _cfg()
    if not (url and key):
        raise WomenUnavailable()
    try:
        res = requests.post(url, json={'action': action, **body},
                            headers={'X-BagsakAni-Key': key}, timeout=15)
    except requests.RequestException as exc:
        logger.warning('women %s failed: %s', action, exc)
        raise WomenUnavailable() from exc
    try:
        data = res.json()
    except ValueError:
        data = {}
    if res.status_code >= 500 or res.status_code in (401, 503):
        logger.warning('women %s answered %s', action, res.status_code)
        raise WomenUnavailable()
    if res.status_code >= 400:
        raise WomenRefused(str(data.get('error') or 'Katahum refused it.'), res.status_code, data)
    return data


def _profile(user):
    from .models import BuyerProfile

    bp, _ = BuyerProfile.objects.get_or_create(user=user)
    return bp


def _apply(bp, data):
    """Store what Women said about her (active, level, group)."""
    area = data.get('area') or {}
    bp.women_member_active = bool(data.get('active', True)) and bool(bp.women_link_id)
    pkg = str(data.get('package') or 'none').upper()
    bp.women_package = pkg if pkg in ('BASIC', 'BASTANTE', 'GALANTE') else 'NONE'
    bp.women_is_senior = bool(data.get('senior_or_pwd'))
    if area:
        bp.women_area_name = str(area.get('name') or '')[:120]
        bp.women_area_id = str(area.get('id') or '')[:64]
    bp.women_synced_at = timezone.now()
    bp.save(update_fields=['women_member_active', 'women_package', 'women_is_senior',
                           'women_area_name', 'women_area_id', 'women_synced_at', 'updated_at'])


def link(user, code):
    """Redeem her code. Raises WomenRefused with Women's sentence on a bad code."""
    code = ''.join(ch for ch in str(code or '').upper() if ch.isalnum())
    if len(code) != 8:
        raise WomenRefused('Type the 8-letter code from Katahum > Me > Link BagsakAni.', 400)
    data = call('link', code=code, external_user=f'bagsakani-user-{user.pk}')
    bp = _profile(user)
    bp.women_link_id = str(data.get('link_id') or '')[:64]
    bp.save(update_fields=['women_link_id', 'updated_at'])
    _apply(bp, {**data, 'active': True})
    cache.delete(_key(user))
    return status(user, force=True)


def unlink(user):
    bp = _profile(user)
    bp.women_link_id = ''
    bp.women_member_active = False
    bp.women_package = 'NONE'
    bp.women_is_senior = False
    bp.save(update_fields=['women_link_id', 'women_member_active', 'women_package',
                           'women_is_senior', 'updated_at'])
    cache.delete(_key(user))


def _key(user):
    return f'women-status:{user.pk}'


def status(user, force=False):
    """Her membership as Women says now (cached 10 minutes). Without a link: not a member."""
    bp = _profile(user)
    if not bp.women_link_id:
        return {'linked': False, 'active': False}
    if not force:
        hit = cache.get(_key(user))
        if hit is not None:
            return hit
    try:
        data = call('member', link_id=bp.women_link_id)
    except WomenUnavailable:
        # Women is down: keep what we last knew for up to a day, then stop.
        fresh = bp.women_synced_at and bp.women_synced_at > timezone.now() - timedelta(days=1)
        return {'linked': True, 'active': bool(bp.women_member_active and fresh),
                'package': bp.women_package.lower(), 'senior_or_pwd': bp.women_is_senior,
                'area': {'name': bp.women_area_name}, 'stale': True}
    _apply(bp, data)
    out = {'linked': True, 'active': bool(data.get('active')), 'package': data.get('package', 'none'),
           'senior_or_pwd': bool(data.get('senior_or_pwd')), 'area': data.get('area') or {}}
    cache.set(_key(user), out, STATUS_TTL)
    return out


def group_delivery(user, lat, lng, weight_kg):
    """Whether her group can bring this cart to her pin, the fee past the free
    km, and its open days. Never cached: it depends on the pin and the load."""
    bp = _profile(user)
    if not bp.women_link_id:
        return {'available': False, 'reason': 'not_linked', 'days': []}
    try:
        data = call('member', link_id=bp.women_link_id, lat=float(lat), lng=float(lng),
                    weight_kg=float(weight_kg or 0))
    except WomenUnavailable:
        return {'available': False, 'reason': 'women_unavailable', 'days': []}
    _apply(bp, data)
    d = data.get('delivery') or {}
    return {**d, 'area': data.get('area') or {}, 'days': data.get('days') or [],
            'available': bool(d.get('available')), 'reason': d.get('reason')}


def place_group_order(order, lines, slot, weight_kg):
    """Send the group-delivery part of an order to Women (idempotent by order number)."""
    bp = _profile(order.user)
    items = '; '.join(f'{i.quantity:g} {i.unit} {i.product_name}' for i in lines)[:500]
    farmers = ', '.join(sorted({i.seller.shop_name for i in lines if i.seller_id}))[:300]
    goods = sum((i.price * i.quantity for i in lines), Decimal('0'))
    return call(
        'order', link_id=bp.women_link_id, external_id=order.order_number, items=items, farmers=farmers,
        goods_total=float(goods), weight_kg=float(weight_kg) if weight_kg is not None else None,
        slot=slot, address=order.delivery_address or '', directions=order.delivery_notes or '',
        phone=order.recipient_phone or getattr(order.user, 'phone', '') or '',
        lat=float(order.delivery_latitude), lng=float(order.delivery_longitude))


def cancel_group_order(order, reason):
    return call('cancel', external_id=order.order_number, reason=reason[:200])


# ---------------------------------------------------------------------------
# 2% WoWFund share: outbox of finished member purchases
# ---------------------------------------------------------------------------
def queue_purchase(order):
    """A member order was completed: queue its 2% report (once)."""
    from .models import MarketSettings, WoWFundEntry
    from .women_membership import _q

    bp = _profile(order.user)
    if not bp.women_link_id:
        return None
    goods = order.subtotal or Decimal('0')
    pct = Decimal(str(MarketSettings.get().women_wowfund_share_percent or 0))
    entry, created = WoWFundEntry.objects.get_or_create(
        idempotency_key=f'wowfund:order:{order.pk}',
        defaults={'area_name': bp.women_area_name or 'Katahum', 'order': order, 'buyer': order.user,
                  'goods_amount': _q(goods), 'share_percent': pct, 'amount': _q(goods * pct / Decimal('100'))})
    if not created and entry.report_status == WoWFundEntry.Report.VOIDED:
        return entry
    return entry


def queue_void(order):
    from .models import WoWFundEntry

    WoWFundEntry.objects.filter(order=order, report_status=WoWFundEntry.Report.REPORTED).update(
        report_status=WoWFundEntry.Report.VOID_PENDING)
    # Never reported: nothing to undo at Women.
    WoWFundEntry.objects.filter(order=order, report_status=WoWFundEntry.Report.PENDING).update(
        report_status=WoWFundEntry.Report.VOIDED)


def flush_purchases(limit=200):
    """Send queued reports. Safe to run again: Women keeps one per order number."""
    from .models import WoWFundEntry

    sent = 0
    qs = (WoWFundEntry.objects.select_related('order', 'buyer')
          .filter(report_status__in=[WoWFundEntry.Report.PENDING, WoWFundEntry.Report.VOID_PENDING])
          .order_by('created_at')[:limit])
    for e in qs:
        try:
            if e.report_status == WoWFundEntry.Report.PENDING:
                bp = _profile(e.buyer) if e.buyer_id else None
                data = call('purchase', link_id=bp.women_link_id if bp else None,
                            external_id=e.order.order_number, goods_total=float(e.goods_amount),
                            completed_at=(e.order.completed_at or e.created_at).isoformat())
                e.report_status = WoWFundEntry.Report.REPORTED
                e.women_amount = Decimal(str(data.get('wowfund_amount') or '0'))
            else:
                call('purchase', external_id=e.order.order_number, status='void')
                e.report_status = WoWFundEntry.Report.VOIDED
            e.reported_at = timezone.now()
            e.last_error = ''
            sent += 1
        except WomenUnavailable:
            break
        except WomenRefused as exc:
            # Not a member at that time, or already settled: record it, stop retrying.
            e.last_error = exc.message[:255]
            e.report_status = (WoWFundEntry.Report.VOIDED if e.report_status == WoWFundEntry.Report.VOID_PENDING
                               else WoWFundEntry.Report.REPORTED)
            e.women_amount = Decimal('0') if e.women_amount is None else e.women_amount
        e.save(update_fields=['report_status', 'reported_at', 'women_amount', 'last_error'])
    return sent


def pull_updates(since=None):
    """Copy Women's delivery progress onto our orders. Returns the newest updated_at seen."""
    from orders.models import Order

    data = call('updates', since=since.isoformat() if since else None)
    newest = since
    for w in data.get('orders') or []:
        order = Order.objects.filter(order_number=w.get('external_id')).first()
        if order is None:
            continue
        order.women_status = str(w.get('status') or '')[:20]
        order.women_delivery_status = str(w.get('delivery_status') or '')[:30]
        fields = ['women_status', 'women_delivery_status']
        order.save(update_fields=fields)
        ts = w.get('updated_at')
        if ts:
            from django.utils.dateparse import parse_datetime

            t = parse_datetime(ts)
            if t and (newest is None or t > newest):
                newest = t
    return newest
