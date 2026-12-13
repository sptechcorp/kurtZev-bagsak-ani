"""
SmartPath Women link, per-farm delivery options, the farmer's delivery
subscription and his delivery lists (owner 2026-12-09).
"""
import math
from datetime import timedelta
from decimal import Decimal

from django.db import transaction
from django.utils import timezone
from rest_framework import permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView

from . import delivery_plan, women_link
from .models import DeliverySeatSubscription, MarketSettings


def _json(v):
    if isinstance(v, Decimal):
        return str(v)
    if isinstance(v, dict):
        return {k: _json(x) for k, x in v.items()}
    if isinstance(v, (list, tuple)):
        return [_json(x) for x in v]
    return v


def _with_prices(user, out):
    """Add what the app shows: her discount (the higher of level and senior/PWD) and the WoWFund share."""
    from .women_membership import member_discount_percent

    cfg = MarketSettings.get()
    out = dict(out)
    out['discount_percent'] = str(member_discount_percent(user, cfg)) if out.get('active') else '0'
    out['wowfund_percent'] = str(cfg.women_wowfund_share_percent or 0)
    out['group_delivery'] = bool(cfg.women_group_delivery_enabled)
    # One sentence the app can show as is (owner 2026-12-09: easy to explain).
    if out.get('active'):
        out['benefit_text'] = (f"{out['discount_percent'].rstrip('0').rstrip('.')}% off every BagsakAni order. "
                               f"{out['wowfund_percent'].rstrip('0').rstrip('.')}% of it goes to your group's WoWFund.")
    return out


class WomenLinkView(APIView):
    """POST {code} links; DELETE unlinks; GET is her status as Women says now."""
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        return Response(_with_prices(request.user, women_link.status(
            request.user, force=request.query_params.get('fresh') == '1')))

    def post(self, request):
        try:
            return Response(_with_prices(request.user, women_link.link(request.user, request.data.get('code'))))
        except women_link.WomenRefused as exc:
            return Response({'error': exc.message}, status=exc.status if exc.status < 500 else 409)
        except women_link.WomenUnavailable:
            return Response({'error': 'Katahum is not answering. Try again in a few minutes.'}, status=503)

    def delete(self, request):
        women_link.unlink(request.user)
        return Response(status=status.HTTP_204_NO_CONTENT)


class DeliveryOptionsView(APIView):
    """POST {items: [{product_id, variant_id?, quantity}], lat, lng}: each farm's ways and fees."""
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        from products.models import Product
        from products.services.pricing import quote

        lines = []
        for entry in request.data.get('items') or []:
            product = Product.objects.filter(id=entry.get('product_id')).select_related('seller', 'commodity').first()
            if product is None or product.seller is None:
                continue
            variant = product.variants.filter(id=entry.get('variant_id'), is_active=True).first() \
                if entry.get('variant_id') else None
            qty = Decimal(str(entry.get('quantity') or 0))
            if qty <= 0:
                continue
            lines.append((product, qty, quote(product, variant, qty).line_total))
        if not lines:
            return Response({'error': 'Your cart is empty.'}, status=400)
        lat, lng = request.data.get('lat'), request.data.get('lng')
        out = delivery_plan.plan(request.user, lines, lat, lng)
        out['before_you_order'] = before_you_order([p for p, _q, _t in lines])
        return Response(_json(out))


def before_you_order(products):
    """What the buyer reads and ticks before ordering (owner 2026-12-09: fewer refunds)."""
    from .models import MarketSettings

    cfg = MarketSettings.get()
    items = []
    for p in products:
        start = p.freshness_start() if hasattr(p, 'freshness_start') else None
        end = getattr(p, 'expires_at', None)
        line = {'product_id': p.pk, 'name': p.name,
                'harvested': start.date().isoformat() if start else None,
                'best_before': end.date().isoformat() if end else None,
                'condition_note': getattr(p, 'condition_note', '') or ''}
        if end:
            days = max(0, (end - timezone.now()).days)
            line['keeps'] = 'Use today' if days == 0 else f'Keeps about {days} more day{"s" if days != 1 else ""}'
        items.append(line)
    rules = [
        'Check the items, amounts and how your order reaches you before you pay.',
        'Most goods are fresh: use them within the days shown. Keep them cool and dry.',
        f'Check your order when it arrives. Report spoiled, damaged, wrong or short goods with a photo '
        f'within {cfg.complaint_window_hours} hours.',
        'Changing your mind is not a reason for a refund.',
    ]
    if cfg.buyer_cancel_minutes:
        rules.insert(1, f'A paid order can be cancelled within {cfg.buyer_cancel_minutes} minutes of ordering.')
    return {'items': items, 'rules': rules, 'must_tick': cfg.require_order_review}


def _seller(request):
    from sellers.models import SellerProfile

    return SellerProfile.objects.filter(user=request.user).first()


def _smartpath_account_set():
    from escrow.transfer import smartpath_account

    return smartpath_account() is not None


class DeliverySeatView(APIView):
    """The farmer's SmartPath Delivery subscription: GET his seats; POST {vehicle} starts the free trial (once)."""
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        seller = _seller(request)
        if seller is None:
            return Response({'error': 'Sellers only.'}, status=403)
        cfg = MarketSettings.get()
        now = timezone.now()
        seats = DeliverySeatSubscription.objects.filter(
            seller=seller, kind=DeliverySeatSubscription.SeatKind.FARMER_OWN_VEHICLE)
        return Response({
            'monthly_fee': str(cfg.delivery_seat_monthly_fee), 'trial_days': cfg.delivery_seat_trial_days,
            # Paid to SmartPath directly (owner 2026-12-10); false until SmartPath's account is set.
            'paid_to': 'smartpath', 'payment_available': _smartpath_account_set(),
            'trial_used': seats.filter(is_trial=True).exists(),
            'active': seats.filter(is_active=True, starts_at__lte=now, ends_at__gte=now).exists(),
            'seats': [{'vehicle': s.vehicle, 'is_trial': s.is_trial, 'starts_at': s.starts_at, 'ends_at': s.ends_at,
                       'monthly_fee': str(s.monthly_fee), 'payment_reference': s.payment_reference}
                      for s in seats.order_by('-ends_at')[:24]],
        })

    @transaction.atomic
    def post(self, request):
        from sellers.models import SellerProfile

        seller = _seller(request)
        if seller is None:
            return Response({'error': 'Sellers only.'}, status=403)
        SellerProfile.objects.select_for_update().filter(pk=seller.pk).first()  # one trial even on a double tap
        vehicle = request.data.get('vehicle') or 'motorcycle'
        if vehicle not in DeliverySeatSubscription.Vehicle.values:
            return Response({'error': 'Choose motorcycle, tricycle, multicab or truck.'}, status=400)
        if DeliverySeatSubscription.objects.filter(seller=seller, is_trial=True).exists():
            return Response({'error': 'The free month is once per farmer. Pay the monthly fee to continue.'}, status=409)
        # Once per phone number too: a second account on the same number gets no second free month.
        digits = ''.join(ch for ch in (seller.phone or '') if ch.isdigit())[-10:]
        if len(digits) == 10 and any(
                ''.join(ch for ch in (phone or '') if ch.isdigit())[-10:] == digits
                for phone in DeliverySeatSubscription.objects.filter(is_trial=True).exclude(seller=seller)
                .values_list('seller__phone', flat=True)):
            return Response({'error': 'This mobile number already had the free month. Pay the monthly fee to continue.'},
                            status=409)
        cfg = MarketSettings.get()
        now = timezone.now()
        DeliverySeatSubscription.objects.create(
            kind=DeliverySeatSubscription.SeatKind.FARMER_OWN_VEHICLE, seller=seller, vehicle=vehicle,
            is_trial=True, monthly_fee=Decimal('0.00'), starts_at=now,
            ends_at=now + timedelta(days=cfg.delivery_seat_trial_days), municipality=getattr(seller, 'municipality', '') or '')
        if not seller.delivery_enabled:
            seller.delivery_enabled = True
            seller.save(update_fields=['delivery_enabled'])
        # Delivery routes this farm's jobs to him while the seat runs.
        from django.db import transaction as _tx

        from delivery_link.services import sync_seat

        seller_pk = seller.pk
        _tx.on_commit(lambda: sync_seat(seller_pk))
        return self.get(request)


class FarmerDeliveryListView(APIView):
    """GET ?date=YYYY-MM-DD: the farmer's day.
    - group: goods to bring to SmartPath Women pickup places (one trip per place),
    - route: his own deliveries in a short order (nearest next, from the farm)."""
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        from orders.models import Order

        seller = _seller(request)
        if seller is None:
            return Response({'error': 'Sellers only.'}, status=403)
        orders = (Order.objects.filter(items__seller=seller)
                  .exclude(status__in=[Order.Status.CANCELLED, Order.Status.COMPLETED])
                  .distinct().order_by('created_at'))
        day = request.query_params.get('date')
        drops, stops = {}, []
        for o in orders:
            mine = next((c for c in (o.delivery_choices or []) if c.get('seller_id') == seller.pk), None)
            if mine is None:
                continue
            if mine.get('method') == 'group':
                if day and str(mine.get('bring_by') or '')[:10] > day:
                    continue
                key = (mine.get('bring_to') or '', str(mine.get('bring_by') or '')[:10])
                d = drops.setdefault(key, {'bring_to': key[0], 'bring_by': mine.get('bring_by'), 'orders': []})
                d['orders'].append({'order_number': o.order_number, 'kg': mine.get('kg'),
                                    'items': [f'{i.quantity:g} {i.unit} {i.product_name}'
                                              for i in o.items.filter(seller=seller)]})
            elif mine.get('method') == 'farmer' and o.delivery_latitude is not None:
                stops.append({'order_number': o.order_number, 'lat': float(o.delivery_latitude),
                              'lng': float(o.delivery_longitude), 'address': o.delivery_address,
                              'fee': mine.get('fee'), 'kg': mine.get('kg')})
        return Response({'group_drops': list(drops.values()), 'route': _nearest_order(seller, stops)})


def _nearest_order(seller, stops):
    """Nearest-next from the farm: a short, simple route for one vehicle."""
    if seller.latitude is None or not stops:
        return stops
    here = (float(seller.latitude), float(seller.longitude))
    left, out = list(stops), []
    while left:
        nxt = min(left, key=lambda s: math.hypot(s['lat'] - here[0], (s['lng'] - here[1]) * math.cos(math.radians(here[0]))))
        out.append(nxt)
        left.remove(nxt)
        here = (nxt['lat'], nxt['lng'])
    return out
