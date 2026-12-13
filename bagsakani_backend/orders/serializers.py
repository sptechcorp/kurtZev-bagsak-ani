from decimal import Decimal
from django.db import transaction
from django.utils import timezone
from rest_framework import serializers
from accounts.serializers import UserSummarySerializer
from config.geo import (
    InvalidCoordinates,
    clean_coordinate_pair,
    straight_line_distance_km,
)
from products.models import Product
from .models import MeetupLocation, Order, OrderItem


class OrderItemSerializer(serializers.ModelSerializer):
    seller_name = serializers.CharField(source='seller.shop_name', read_only=True)
    seller_id = serializers.IntegerField(source='seller.id', read_only=True)
    seller_phone = serializers.CharField(source='seller.phone', read_only=True, default='')
    seller_address = serializers.CharField(source='seller.address', read_only=True, default='')
    seller_latitude = serializers.DecimalField(
        source='seller.latitude', max_digits=10, decimal_places=6, read_only=True, default=None
    )
    seller_longitude = serializers.DecimalField(
        source='seller.longitude', max_digits=10, decimal_places=6, read_only=True, default=None
    )
    distance_km = serializers.SerializerMethodField()
    total_price = serializers.DecimalField(max_digits=10, decimal_places=2, read_only=True)
    is_priced_by_weight = serializers.SerializerMethodField()
    scale_photo_url = serializers.SerializerMethodField()

    class Meta:
        model = OrderItem
        fields = [
            'id',
            'product',
            'seller_id',
            'seller_name',
            'seller_phone',
            'seller_address',
            'seller_latitude',
            'seller_longitude',
            'distance_km',
            'product_name',
            'variant',
            'variant_label',
            'quantity',
            'price',
            'standard_price',
            'pricing_rule',
            'is_preorder',
            'expected_harvest_date',
            'unit',
            'image_url',
            'total_price',
            'commission_rate',
            'commission_amount',
            'seller_net',
            'is_suki',
            'is_priced_by_weight',
            'ordered_quantity',
            'actual_weight',
            'scale_photo_url',
            'weighed_at',
            'weight_status',
            'weight_adjustment_amount',
            'weight_over_tolerance',
        ]

    def get_is_priced_by_weight(self, obj):
        from .weighing import is_weight_unit
        return is_weight_unit(obj.unit)

    def get_scale_photo_url(self, obj):
        if not obj.scale_photo:
            return ''
        request = self.context.get('request')
        url = obj.scale_photo.url
        return request.build_absolute_uri(url) if request else url

    def get_distance_km(self, obj):
        """
        Straight-line distance from this seller's farm to the buyer's drop-off
        point. ``None`` whenever either end has no coordinates — which is the
        normal case for meet-up, pickup, and pre-existing orders.
        """
        if obj.seller is None:
            return None
        order = obj.order
        return straight_line_distance_km(
            obj.seller.latitude,
            obj.seller.longitude,
            order.delivery_latitude,
            order.delivery_longitude,
        )


class DeliveryLocationMixin:
    """
    Range-checks the buyer's drop-off coordinates on every write path.

    Coordinates coming from the app are never trusted, and latitude/longitude
    must always arrive together so an order can never hold half a pin.
    """

    def validate(self, attrs):
        attrs = super().validate(attrs)

        if 'delivery_latitude' not in attrs and 'delivery_longitude' not in attrs:
            return attrs

        instance = getattr(self, 'instance', None)
        latitude = attrs.get(
            'delivery_latitude', getattr(instance, 'delivery_latitude', None)
        )
        longitude = attrs.get(
            'delivery_longitude', getattr(instance, 'delivery_longitude', None)
        )

        try:
            latitude, longitude = clean_coordinate_pair(latitude, longitude)
        except InvalidCoordinates as error:
            raise serializers.ValidationError({'delivery_latitude': str(error)})

        attrs['delivery_latitude'] = latitude
        attrs['delivery_longitude'] = longitude
        return attrs


class OrderSerializer(serializers.ModelSerializer):
    items = OrderItemSerializer(many=True, read_only=True)
    user = UserSummarySerializer(read_only=True)
    status_display = serializers.CharField(source='get_status_display', read_only=True)
    payment_method_display = serializers.CharField(source='get_payment_method_display', read_only=True)
    transaction_method_display = serializers.CharField(source='get_transaction_method_display', read_only=True)
    review_status = serializers.SerializerMethodField()
    # `delivery_notes` is the stored column; `delivery_instructions` is the
    # name the delivery-location API speaks. Both read and write the same text.
    delivery_instructions = serializers.CharField(
        source='delivery_notes', required=False, allow_blank=True
    )
    has_delivery_location = serializers.BooleanField(read_only=True)
    estimated_distance_km = serializers.SerializerMethodField()
    money = serializers.SerializerMethodField()
    # Confirm first (delivery_link.flow): per farm, how it comes and where it is.
    delivery_farms = serializers.SerializerMethodField()
    payable = serializers.SerializerMethodField()
    pay_by = serializers.SerializerMethodField()
    waiting_delivery_until = serializers.SerializerMethodField()
    # Every farm's goods were handed over by a rider; the buyer has not tapped Received yet.
    goods_delivered = serializers.SerializerMethodField()

    class Meta:
        model = Order
        fields = [
            'id',
            'order_number',
            'awaiting_delivery',
            'goods_delivered',
            'delivery_farms',
            'payable',
            'pay_by',
            'waiting_delivery_until',
            'user',
            'status',
            'status_display',
            'payment_method',
            'payment_method_display',
            'transaction_method',
            'transaction_method_display',
            'meetup_details',
            'subtotal',
            'shipping_fee',
            'buyer_platform_fee',
            'member_discount_amount',
            'wowfund_amount',
            'total_amount',
            'recipient_name',
            'recipient_phone',
            'delivery_address',
            'delivery_latitude',
            'delivery_longitude',
            'has_delivery_location',
            'delivery_notes',
            'delivery_instructions',
            'estimated_distance_km',
            'tracking_number',
            'is_preorder',
            'for_someone_else',
            'cancelled_by',
            'money',
            'items',
            'review_status',
            'created_at',
            'updated_at',
        ]

    FARM_KEYS = ('seller_id', 'method', 'state', 'fee', 'service', 'slot', 'delivered_by', 'confirm_by',
                 'window_from', 'window_to', 'rider_name', 'note', 'was_method', 'was_fee', 'km')

    def get_delivery_farms(self, obj):
        names = {i.seller_id: i.seller.shop_name for i in obj.items.all() if i.seller_id}
        viewer = self._viewing_seller(obj)
        out = []
        for c in obj.delivery_choices or []:
            if viewer is not None and c.get('seller_id') != viewer.pk:
                continue
            row = {k: c.get(k) for k in self.FARM_KEYS}
            row['shop_name'] = names.get(c.get('seller_id'), '')
            row['state'] = row['state'] or ('pickup' if c.get('method') == 'pickup' else 'legacy')
            if row['state'] == 'released':
                self._add_rider_progress(obj, row, buyer_view=viewer is None and self._is_buyer(obj))
            out.append(row)
        return out

    def _is_buyer(self, obj):
        request = self.context.get('request')
        return bool(request and getattr(request, 'user', None) and request.user.pk == obj.user_id)

    def _add_rider_progress(self, obj, row, buyer_view):
        """Where the rider is, and (buyer only) the hand-over code the rider asks for."""
        from delivery_link.models import DeliveryBooking
        from delivery_link.views import pin_json

        booking = (DeliveryBooking.objects.filter(order=obj, seller_id=row.get('seller_id'))
                   .order_by('-created_at').first())
        if booking is None:
            return
        row['booking_status'] = booking.status
        if buyer_view:
            row.update(pin_json(obj, booking))

    def get_goods_delivered(self, obj):
        if obj.status != Order.Status.TO_RECEIVE:
            return False
        if any(c.get('method') == 'pickup' or c.get('state') == 'pickup' for c in obj.delivery_choices or []):
            return False  # part of it still waits for her at a farm
        live = [b.status for b in obj.delivery_bookings.all() if b.status not in ('cancelled', 'unavailable')]
        return bool(live) and all(s == 'delivered' for s in live)

    def get_payable(self, obj):
        return (obj.payment_method == Order.PaymentMethod.ONLINE and obj.status == Order.Status.TO_PAY
                and not obj.awaiting_delivery)

    def get_pay_by(self, obj):
        if not self.get_payable(obj):
            return None
        from datetime import timedelta

        from market.models import MarketSettings

        return (obj.pay_clock_start + timedelta(minutes=MarketSettings.get().transfer_payment_minutes)).isoformat()

    def get_waiting_delivery_until(self, obj):
        if not obj.awaiting_delivery:
            return None
        times = [c.get('confirm_by') for c in obj.delivery_choices or []
                 if c.get('state') in ('booking', 'waiting') and c.get('confirm_by')]
        return max(times) if times else None

    def get_money(self, obj):
        """Held money for this order (escrow app), or None for a plain cash order."""
        from escrow.services import order_money

        return order_money(obj)

    def get_estimated_distance_km(self, obj):
        """
        Farthest straight-line seller-to-drop-off distance in this order, so a
        multi-seller order reports the whole trip rather than the nearest farm.
        Straight-line only — not a road/driving distance.
        """
        if not obj.has_delivery_location:
            return None

        distances = []
        for item in obj.items.all():
            if item.seller is None:
                continue
            distance = straight_line_distance_km(
                item.seller.latitude,
                item.seller.longitude,
                obj.delivery_latitude,
                obj.delivery_longitude,
            )
            if distance is not None:
                distances.append(distance)

        return max(distances) if distances else None

    def _viewing_seller(self, obj):
        """
        The viewer's shop when they read this order as one of its sellers
        (not the buyer, not staff), else None. One checkout can hold several
        shops' items, and each shop may only see its own lines.
        """
        request = self.context.get('request')
        user = getattr(request, 'user', None)
        if user is None or not user.is_authenticated:
            return None
        if obj.user_id == user.id or getattr(user, 'is_admin_user', False):
            return None
        return getattr(user, 'seller_profile', None)

    def to_representation(self, instance):
        data = super().to_representation(instance)
        seller = self._viewing_seller(instance)
        if seller is not None:
            data['items'] = [item for item in data.get('items', []) if item.get('seller_id') == seller.id]
            # The farmer's own money in this order, in pesos.
            data['seller_summary'] = _seller_money(data['items'])
            # The buyer's name and the checkout recipient/phone are what a
            # seller needs to fulfil; the account email is not theirs to see.
            if isinstance(data.get('user'), dict):
                data['user'].pop('email', None)
        return data

    def get_review_status(self, obj):
        """
        Whether the buyer can still leave a review for this transaction, and
        which sellers are outstanding. Only the buyer sees a reviewable state.
        """
        from reviews.services import order_review_state

        request = self.context.get('request')
        return order_review_state(obj, request.user if request else None)


def _seller_money(items):
    sale = commission = net = Decimal('0.00')
    known = False
    rates = set()
    suki = False
    for item in items:
        sale += Decimal(str(item.get('total_price') or '0'))
        if item.get('commission_amount') is not None:
            known = True
            commission += Decimal(str(item['commission_amount']))
            net += Decimal(str(item['seller_net']))
            if item.get('commission_rate') is not None:
                rates.add(Decimal(str(item['commission_rate'])))
            suki = suki or bool(item.get('is_suki'))
    if not known:
        return None
    return {
        'sale': str(sale.quantize(Decimal('0.01'))),
        'commission': str(commission),
        'you_receive': str(net),
        # One rate per farm per order; null if lines somehow differ.
        'rate': str(next(iter(rates))) if len(rates) == 1 else None,
        'suki': suki,
    }


class OrderItemCreateInputSerializer(serializers.Serializer):
    """
    Only identifiers and quantity are accepted from the client. Names, prices
    and sellers are always resolved from the database at checkout time so a
    tampered request cannot change what an order costs.
    """
    product_id = serializers.IntegerField(required=True)
    variant_id = serializers.IntegerField(required=False, allow_null=True)
    quantity = serializers.DecimalField(max_digits=10, decimal_places=2)
    # The unit price the buyer agreed to (after a PRICE_CHANGED answer); only
    # ever compared against, never charged.
    seen_unit_price = serializers.DecimalField(max_digits=10, decimal_places=2, required=False, allow_null=True)

    def validate_quantity(self, value):
        if value is None or value <= Decimal('0'):
            raise serializers.ValidationError("Quantity must be greater than 0.")
        return value


# Delivery is the only method that incurs a shipping fee; meet-up and store
# pickup are handled directly between buyer and seller.
DELIVERY_SHIPPING_FEE = Decimal('45.00')


def _available_stock(product, variant):
    """The stock pool an order line draws from: variant, pre-order allocation, or on-hand."""
    if variant is not None:
        return variant.stock
    if product.is_preorder:
        return product.preorder_quantity or Decimal('0')
    return product.quantity


def _delivery_capacity_reached(seller):
    """A Pro seller's optional daily delivery cap, applied while their plan is active."""
    from django.utils import timezone
    from products.services.pricing import seller_has_paid_feature
    from subscriptions import plans

    cap = seller.delivery_max_orders_per_day
    if not cap or not seller_has_paid_feature(seller, plans.STORE_CUSTOMIZATION):
        return False
    today = timezone.localdate()
    start = timezone.make_aware(timezone.datetime(today.year, today.month, today.day))
    booked = Order.objects.filter(
        items__seller=seller,
        transaction_method=Order.TransactionMethod.DELIVERY,
        created_at__gte=start,
    ).exclude(status=Order.Status.CANCELLED).distinct().count()
    return booked >= cap


FARM_REASONS = {
    'no_subscription': "does not deliver (no SmartPath Delivery subscription). Choose pickup.",
    'not_offered': "does not offer delivery. Choose pickup.",
    'full': "has no delivery room left today. Choose pickup or try tomorrow.",
    'too_far': "does not deliver that far. Choose pickup.",
    'too_heavy': "cannot carry that much in one trip. Choose pickup or a smaller order.",
    'no_pin': "needs your delivery pin on the map.",
    'group_off': "group delivery is not offered. Choose pickup or delivery.",
    'delivery_off': "delivery is not connected right now. Choose pickup.",
    'farm_not_pinned': "has not pinned the farm on the map yet. Choose pickup.",
    'no_rider': "no delivery for this farm right now. Choose pickup.",
    'no_price': "delivery has no price for this trip. Choose pickup.",
    'use_deliver': "choose Deliver to me.",
    'not_member': "group delivery is for Katahum members (link your account first).",
    'farm_far_from_group': "is too far from your Katahum group's pickup place for group delivery.",
    'too_far_group': "your home is past your group's delivery distance.",
}


class OrderCreateSerializer(DeliveryLocationMixin, serializers.ModelSerializer):
    items = OrderItemCreateInputSerializer(many=True, write_only=True)
    delivery_instructions = serializers.CharField(
        source='delivery_notes', required=False, allow_blank=True
    )
    # Per farm (seller id -> pickup | deliver); see market.delivery_plan.
    # 'farmer' is the old app's word for delivery; 'group' is refused (no
    # free delivery, owner 2026-12-10).
    farm_delivery = serializers.DictField(
        child=serializers.ChoiceField(choices=['pickup', 'deliver', 'farmer', 'rider', 'group']),
        required=False, write_only=True)
    # Per farm (seller id -> a delivery-day slot's "from"): the cheaper
    # delivery-day price instead of as soon as possible.
    farm_slot = serializers.DictField(child=serializers.CharField(allow_blank=True), required=False,
                                      write_only=True)
    # The SmartPath Women delivery day (ISO time) when any farm goes by group.
    group_day = serializers.CharField(required=False, allow_blank=True, allow_null=True, write_only=True)
    # "I checked my order: items, amounts, how it comes, and that fresh goods
    # keep only a few days." Required when MarketSettings.require_order_review.
    reviewed = serializers.BooleanField(required=False, default=False, write_only=True)

    class Meta:
        model = Order
        fields = [
            'id',
            'order_number',
            'payment_method',
            'transaction_method',
            'meetup_details',
            'subtotal',
            'shipping_fee',
            'buyer_platform_fee',
            'member_discount_amount',
            'wowfund_amount',
            'total_amount',
            'recipient_name',
            'recipient_phone',
            'delivery_address',
            'delivery_latitude',
            'delivery_longitude',
            'delivery_notes',
            'delivery_instructions',
            'for_someone_else',
            'items',
            'farm_delivery',
            'farm_slot',
            'group_day',
            'reviewed',
            'delivery_choices',
            'group_slot',
            'group_slot_label',
            'group_extra_fee',
            'created_at',
        ]
        # Money is computed server-side, never accepted from the client.
        read_only_fields = [
            'id',
            'order_number',
            'subtotal',
            'shipping_fee',
            'buyer_platform_fee',
            'member_discount_amount',
            'wowfund_amount',
            'total_amount',
            'delivery_choices',
            'group_slot',
            'group_slot_label',
            'group_extra_fee',
            'created_at',
        ]

    def validate_payment_method(self, value):
        if value == Order.PaymentMethod.ONLINE:
            from escrow.services import online_available

            if not online_available():
                raise serializers.ValidationError(
                    'Paying in the app is not available yet. Please choose cash on delivery.'
                )
            return value
        if value and value != Order.PaymentMethod.COD:
            raise serializers.ValidationError(
                'Choose cash on delivery or pay to account (GCash).'
            )
        return value or Order.PaymentMethod.COD

    def _estimated_total(self, resolved, transaction_method):
        from products.services.pricing import quote

        total = sum((quote(line['product'], line['variant'], line['quantity']).line_total for line in resolved),
                    Decimal('0.00'))
        if transaction_method == Order.TransactionMethod.DELIVERY:
            total += DELIVERY_SHIPPING_FEE
        return total

    def _check_trust(self, attrs, resolved):
        """Trust level (market.trust): 402 pay online first / 409 not now. Skipped for orders the system makes."""
        if self.context.get('skip_trust'):
            return
        from market import trust

        user = self.context['request'].user
        method = attrs.get('payment_method') or Order.PaymentMethod.COD
        trust.check_order(
            user,
            self._estimated_total(resolved, attrs['transaction_method']),
            is_cod=method == Order.PaymentMethod.COD,
            for_someone_else=bool(attrs.get('for_someone_else')),
        )

    def validate(self, attrs):
        attrs = super().validate(attrs)

        items = attrs.get('items') or []
        if not items:
            raise serializers.ValidationError({'items': 'Your order must contain at least one item.'})

        transaction_method = attrs.get('transaction_method') or Order.TransactionMethod.MEET_UP
        farm_choice = attrs.get('farm_delivery')
        if farm_choice is not None:
            # Any farm delivered (farmer or group) makes it a delivery order.
            transaction_method = (Order.TransactionMethod.DELIVERY
                                  if any(v != 'pickup' for v in farm_choice.values())
                                  else Order.TransactionMethod.PICKUP)
        attrs['transaction_method'] = transaction_method

        # Resolve every line against the database.
        resolved = []
        for entry in items:
            product = Product.objects.filter(
                id=entry['product_id']
            ).select_related('seller').first()

            if product is None:
                raise serializers.ValidationError(
                    {'items': f"Product #{entry['product_id']} no longer exists."}
                )
            from products.services.visibility import is_publicly_listed
            if not product.is_available or not is_publicly_listed(product):
                raise serializers.ValidationError(
                    {'items': f"'{product.name}' is no longer available."}
                )
            if product.seller is None:
                raise serializers.ValidationError(
                    {'items': f"'{product.name}' has no seller and cannot be ordered."}
                )

            variant = None
            active_variants = product.variants.filter(is_active=True)
            if entry.get('variant_id'):
                variant = active_variants.filter(id=entry['variant_id']).first()
                if variant is None:
                    raise serializers.ValidationError(
                        {'items': f"The selected option for '{product.name}' is no longer available."}
                    )
            elif active_variants.exists():
                raise serializers.ValidationError(
                    {'items': f"Please choose an option for '{product.name}'."}
                )

            quantity = entry['quantity']
            available = _available_stock(product, variant)
            if available <= 0:
                raise serializers.ValidationError({
                    'items': (
                        f"'{product.name}{f' ({variant.label})' if variant else ''}' is sold out. "
                        'Remove it from your cart.'
                    )
                })
            if quantity > available:
                raise serializers.ValidationError({
                    'items': (
                        f"Only {int(available)} left of '{product.name}"
                        f"{f' ({variant.label})' if variant else ''}'."
                    )
                })

            resolved.append({
                'product': product,
                'variant': variant,
                'quantity': quantity,
                'seen_unit_price': entry.get('seen_unit_price'),
            })

        # A pre-order waits for a harvest, so it cannot share an order with
        # produce that ships now.
        preorder_flags = {line['product'].is_preorder for line in resolved}
        if len(preorder_flags) > 1:
            raise serializers.ValidationError({
                'items': 'Pre-order items must be checked out separately from items available now.',
            })
        attrs['is_preorder'] = preorder_flags == {True}

        # Delivery is only permitted when every seller in the order supports it
        # (old apps; with farm_delivery each farm is checked in create()).
        if transaction_method == Order.TransactionMethod.DELIVERY:
            for line in (resolved if farm_choice is None else []):
                seller = line['product'].seller
                if not seller.delivery_enabled:
                    raise serializers.ValidationError({
                        'transaction_method': (
                            f"{seller.shop_name} does not offer delivery. "
                            f"Please choose meet up or store pickup."
                        )
                    })
                if _delivery_capacity_reached(seller):
                    raise serializers.ValidationError({
                        'transaction_method': (
                            f"{seller.shop_name} has reached today's delivery capacity. "
                            f"Please choose meet up or store pickup."
                        )
                    })

            if not (attrs.get('delivery_address') or '').strip():
                raise serializers.ValidationError(
                    {'delivery_address': 'A delivery address is required for delivery orders.'}
                )
            if not (attrs.get('recipient_name') or '').strip():
                raise serializers.ValidationError(
                    {'recipient_name': 'A recipient name is required for delivery orders.'}
                )
            # An exact drop-off pin is what makes the delivery findable; a text
            # address alone is not enough.
            if attrs.get('delivery_latitude') is None or attrs.get('delivery_longitude') is None:
                raise serializers.ValidationError({
                    'delivery_latitude': (
                        'Please select your delivery location before placing your order.'
                    )
                })

        # For someone else: the delivery PIN goes to that person, so their
        # name and phone are needed whatever the hand-over.
        if attrs.get('for_someone_else'):
            if not (attrs.get('recipient_name') or '').strip():
                raise serializers.ValidationError(
                    {'recipient_name': 'Enter the name of the person who will receive it.'})
            if len(''.join(ch for ch in (attrs.get('recipient_phone') or '') if ch.isdigit())) < 10:
                raise serializers.ValidationError(
                    {'recipient_phone': 'Enter the mobile number of the person who will receive it.'})

        if farm_choice and any(v == 'group' for v in farm_choice.values()):
            raise serializers.ValidationError({'farm_delivery': (
                'Group delivery is no longer offered. Choose pick up at the farm or Deliver to me.')})
        if (attrs.get('payment_method') or Order.PaymentMethod.COD) == Order.PaymentMethod.COD:
            # A farm that owes BagsakAni too much from cash sales takes no cash (market.farmer_cod).
            from market.farmer_cod import check_cash_order

            sellers = {line['product'].seller_id: line['product'].seller for line in resolved}
            message = check_cash_order(sellers.values())
            if message:
                raise serializers.ValidationError({'payment_method': message})
        from market.models import MarketSettings

        if MarketSettings.get().require_order_review and not attrs.get('reviewed'):
            raise serializers.ValidationError({'reviewed': (
                'Please check your order first: the items, the amounts, how it reaches you, and how long '
                'fresh goods keep. Then tick "I checked my order".')})
        self._check_trust(attrs, resolved)
        attrs['resolved_items'] = resolved
        return attrs

    def _plan_farms(self, user, locked_lines, farm_choice, farm_slot, validated_data):
        """
        Check every farm's choice against market.delivery_plan; the fees are
        ours (BagsakAni Delivery's), never the app's. A delivered farm always
        has a price above zero (owner 2026-12-10: no free delivery).
        Returns (shipping, choices, confirm_first).
        """
        from market import delivery_plan

        lat, lng = validated_data.get('delivery_latitude'), validated_data.get('delivery_longitude')
        lines = [(p, q, pr.line_total) for p, _v, q, pr in locked_lines]
        pl = delivery_plan.plan(user, lines, lat, lng)
        cod = (validated_data.get('payment_method') or Order.PaymentMethod.COD) == Order.PaymentMethod.COD
        shipping, choices, confirm_first = Decimal('0.00'), [], False
        for row in pl['farms']:
            choice = farm_choice.get(str(row['seller_id']), 'pickup')
            if choice in ('farmer', 'rider') and pl.get('delivery_connected'):
                choice = 'deliver'
            opt = row['options'].get(choice) or {'available': False}
            if not opt.get('available'):
                reason = opt.get('reason') or ''
                text = FARM_REASONS.get(reason) or opt.get('message') or 'cannot deliver this. Choose pickup.'
                raise serializers.ValidationError({'farm_delivery': f"{row['shop_name']}: {text}"})
            fee = Decimal(str(opt.get('fee') or '0')).quantize(Decimal('0.01'))
            entry = {'seller_id': row['seller_id'], 'method': 'pickup', 'fee': '0.00',
                     'km': row['km'], 'kg': row['kg']}
            if choice == 'pickup':
                choices.append(entry)
                continue
            if fee <= 0:
                # Never a free delivery: a trip without a price is pick up only.
                raise serializers.ValidationError({'farm_delivery': f"{row['shop_name']}: {FARM_REASONS['no_price']}"})
            if choice == 'farmer':
                # BagsakAni Delivery not connected: the farmer books after payment (as before).
                entry.update(method='farmer', fee=str(fee), state='legacy',
                             breakdown={k: str(v) for k, v in (opt.get('breakdown') or {}).items()},
                             vehicle=opt.get('vehicle'),
                             delivered_by={'kind': 'farmer', 'name': ''})
                shipping += fee
                choices.append(entry)
                continue
            who = opt.get('delivered_by') or {'kind': 'rider', 'name': ''}
            if cod and who.get('kind') != 'farmer':
                # A group's rider never carries a farm's cash.
                raise serializers.ValidationError({'payment_method': (
                    f"{row['shop_name']}: delivered by a group's rider, so it is paid in the app first "
                    '(pay to account). Cash on delivery is only for farmers who deliver themselves.')})
            slot = (farm_slot or {}).get(str(row['seller_id'])) or ''
            service = 'express'
            if slot:
                day = opt.get('day') or {}
                from django.utils.dateparse import parse_datetime

                want = parse_datetime(slot)
                match = next((sl for sl in day.get('slots') or []
                              if want is not None and parse_datetime(str(sl.get('from') or '')) == want), None)
                if match is None:
                    raise serializers.ValidationError({'farm_slot': (
                        f"{row['shop_name']}: that delivery day is full or closed. Choose another day or "
                        'as soon as possible.')})
                fee = Decimal(str(day['fee'])).quantize(Decimal('0.01'))
                service, slot = 'run', match['from']
            entry.update(method='farmer' if who.get('kind') == 'farmer' else 'rider', fee=str(fee),
                         state='booking', service=service, slot=slot or None, delivered_by=who,
                         own_rider_id=opt.get('own_rider_id'))
            shipping += fee
            confirm_first = True
            choices.append(entry)
        return shipping, choices, confirm_first

    @transaction.atomic
    def create(self, validated_data):
        from products.services.pricing import quote

        validated_data.pop('items', None)
        resolved = validated_data.pop('resolved_items')
        is_preorder = validated_data.pop('is_preorder', False)
        user = self.context['request'].user

        transaction_method = validated_data.get('transaction_method')

        # Re-read products/variants under a row lock so two buyers racing for
        # the last unit cannot both succeed.
        subtotal = Decimal('0.00')
        locked_lines = []

        for line in resolved:
            product = Product.objects.select_for_update(of=('self',)).select_related('seller__user').get(id=line['product'].id)
            variant = None
            if line['variant'] is not None:
                variant = product.variants.select_for_update().filter(id=line['variant'].id).first()
                if variant is None:
                    raise serializers.ValidationError(
                        {'items': f"The selected option for '{product.name}' is no longer available."}
                    )

            quantity = line['quantity']
            available = _available_stock(product, variant)
            if quantity > available:
                raise serializers.ValidationError({
                    'items': (
                        f"'{product.name}' sold out while you were checking out. "
                        f"Only {int(available)} left."
                    )
                })

            # The price is always recomputed here from the database: standard,
            # Bagsak Presyo, scheduled sale or bulk tier — never the client's.
            price = quote(product, variant, quantity)
            subtotal += price.line_total
            locked_lines.append((product, variant, quantity, price))

        # The buyer pays no more than the price they saw (orders.price_guard).
        from .price_guard import check as check_prices

        savings = check_prices(user, [(p, v, pr, line.get('seen_unit_price'), None)
                                      for line, (p, v, _q, pr) in zip(resolved, locked_lines)])

        # Farmers not yet on RSBSA / FishR (provisional) have an order-size cap.
        from producers.gate import check_provisional_order_value
        check_provisional_order_value((p, pr.line_total) for p, _v, _q, pr in locked_lines)

        from market import women_link
        from market.models import MarketSettings
        from market.women_membership import check_delivery_access, compute_member_pricing

        cfg = MarketSettings.get()
        farm_choice = validated_data.pop('farm_delivery', None)
        farm_slot = validated_data.pop('farm_slot', None) or {}
        validated_data.pop('group_day', None)
        reviewed = bool(validated_data.pop('reviewed', False))
        sellers_in_order = list({p.seller for p, _v, _q, _pr in locked_lines if p.seller_id})
        # Membership as SmartPath Women says now (cached 10 minutes), never by email.
        women_link.status(user)
        member_discount, wowfund_amount, is_women = compute_member_pricing(user, subtotal, cfg)

        choices, confirm_first = [], False
        if farm_choice is not None:
            shipping_fee, choices, confirm_first = self._plan_farms(
                user, locked_lines, farm_choice, farm_slot, validated_data)
        elif transaction_method == Order.TransactionMethod.DELIVERY:
            allowed, route_kind, reason = check_delivery_access(user, sellers_in_order, cfg)
            if not allowed:
                raise serializers.ValidationError({'transaction_method': reason})
            shipping_fee = DELIVERY_SHIPPING_FEE
        else:
            shipping_fee = Decimal('0.00')

        buyer_platform_fee = (cfg.buyer_platform_fee or Decimal('0.00')).quantize(Decimal('0.01'))
        total_amount = max(
            Decimal('0.00'),
            (subtotal - member_discount + shipping_fee + buyer_platform_fee).quantize(Decimal('0.01')),
        )

        order = Order.objects.create(
            user=user,
            subtotal=subtotal.quantize(Decimal('0.01')),
            shipping_fee=shipping_fee,
            buyer_platform_fee=buyer_platform_fee,
            member_discount_amount=member_discount,
            wowfund_amount=wowfund_amount,
            total_amount=total_amount,
            status=(
                Order.Status.TO_PAY if validated_data.get('payment_method') == Order.PaymentMethod.ONLINE
                else Order.Status.PREORDER if is_preorder else Order.Status.TO_SHIP
            ),
            is_preorder=is_preorder,
            delivery_choices=choices,
            # Not payable until every delivered farm is accepted or turned
            # into pick up (delivery_link.flow).
            awaiting_delivery=confirm_first,
            reviewed_at=timezone.now() if reviewed else None,
            **validated_data
        )
        order.price_savings = savings
        if order.payment_method == Order.PaymentMethod.ONLINE:
            from escrow.services import ensure_order_escrow
            ensure_order_escrow(order)

        from farmtools.models import StockChange
        from farmtools.stock import log as stock_log

        StockReason = StockChange.Reason
        low_stock = []
        for product, variant, quantity, price in locked_lines:
            OrderItem.objects.create(
                order=order,
                product=product,
                seller=product.seller,
                variant=variant,
                product_name=product.name,
                variant_label=variant.label if variant else '',
                quantity=quantity,
                price=price.unit_price,
                standard_price=price.standard_price,
                pricing_rule=price.rule,
                is_preorder=product.is_preorder,
                expected_harvest_date=product.expected_harvest_date if product.is_preorder else None,
                unit=product.unit,
                image_url=product.image.url if product.image else '',
            )

            # Deduct the reserved stock from the pool the buyer actually drew from.
            if variant is not None:
                variant.stock = variant.stock - quantity
                variant.save(update_fields=['stock', 'updated_at'])
            if product.is_preorder and variant is None:
                product.preorder_quantity = max(Decimal('0.00'), (product.preorder_quantity or Decimal('0')) - quantity)
                product.save(update_fields=['preorder_quantity', 'updated_at'])
            else:
                product.quantity = max(Decimal('0.00'), product.quantity - quantity)
                product.save(update_fields=['quantity', 'updated_at'])
                low_stock.append(product)
                stock_log(product, variant, -quantity, StockReason.ORDER, by=user, order=order)

        def remind_low_stock():
            from products.services.alerts import notify_low_stock
            for product in low_stock:
                try:
                    notify_low_stock(product)
                except Exception:  # pragma: no cover - never affects the order
                    pass

        transaction.on_commit(remind_low_stock)
        from delivery_link import flow

        flow.log(order, 'placed', f'Order placed: {order.order_number}, total P{order.total_amount:,.2f}.', by=user)
        if confirm_first:
            order_pk = order.pk
            transaction.on_commit(lambda: flow.book_order(order_pk))
        from market.commission import apply_to_order
        apply_to_order(order)

        def flag_far_first_order():
            from market.abuse import check_far_first_order
            try:
                check_far_first_order(order)
            except Exception:  # pragma: no cover - a staff signal never affects the order
                pass

        transaction.on_commit(flag_far_first_order)
        return order


class OrderStatusUpdateSerializer(serializers.ModelSerializer):
    class Meta:
        model = Order
        fields = ['status', 'tracking_number']

    def validate_status(self, value):
        # A buyer's cancellation is final: the seller cannot revive the order.
        if self.instance is not None and self.instance.status == Order.Status.CANCELLED:
            raise serializers.ValidationError('This order was cancelled by the buyer.')
        # Only the seller's harvest turns a pre-order into a shippable order;
        # a normal order can never be moved back into the pre-order state.
        if value == Order.Status.PREORDER and self.instance is not None and not self.instance.is_preorder:
            raise serializers.ValidationError('Only pre-orders can be in the pre-order state.')
        # Money is confirmed by PayMongo only, never by a status change.
        if value == Order.Status.TO_PAY:
            raise serializers.ValidationError('Only the payment can change this.')
        if self.instance is not None and self.instance.status == Order.Status.TO_PAY:
            raise serializers.ValidationError('Wait until the buyer has paid online.')
        # Held money is released when the buyer confirms (or 24 h after it arrives).
        if (value == Order.Status.COMPLETED and self.instance is not None
                and self.instance.payment_method == Order.PaymentMethod.ONLINE):
            raise serializers.ValidationError(
                'The buyer confirms they received it; if they do not, it completes by itself after the '
                'complaint time.')
        return value


class OrderMeetupSerializer(serializers.ModelSerializer):
    """The agreed meeting place of a meet-up order — plain text, never blank."""

    class Meta:
        model = Order
        fields = ['meetup_details']

    def validate_meetup_details(self, value):
        value = (value or '').strip()
        if not value:
            raise serializers.ValidationError('Please enter a meeting place.')
        return value


class OrderDeliveryLocationSerializer(DeliveryLocationMixin, serializers.ModelSerializer):
    """
    The buyer's drop-off point for a single order — used by
    ``GET|PATCH /api/orders/{id}/delivery-location/``.

    Read access is limited by the view to the buyer, the sellers fulfilling the
    order, and staff. Buyer coordinates are never part of any public payload.
    """
    delivery_instructions = serializers.CharField(
        source='delivery_notes', required=False, allow_blank=True
    )
    has_delivery_location = serializers.BooleanField(read_only=True)
    estimated_distance_km = serializers.SerializerMethodField()

    class Meta:
        model = Order
        fields = [
            'id',
            'order_number',
            'transaction_method',
            'delivery_address',
            'delivery_latitude',
            'delivery_longitude',
            'delivery_instructions',
            'has_delivery_location',
            'estimated_distance_km',
            'updated_at',
        ]
        read_only_fields = [
            'id',
            'order_number',
            'transaction_method',
            'has_delivery_location',
            'estimated_distance_km',
            'updated_at',
        ]

    def get_estimated_distance_km(self, obj):
        """Farthest straight-line seller-to-drop-off distance; never a route."""
        return OrderSerializer.get_estimated_distance_km(self, obj)

    def validate_delivery_address(self, value):
        value = (value or '').strip()
        if not value:
            raise serializers.ValidationError('A delivery address is required.')
        return value

    def validate(self, attrs):
        attrs = super().validate(attrs)

        instance = self.instance
        latitude = attrs.get('delivery_latitude', instance.delivery_latitude)
        longitude = attrs.get('delivery_longitude', instance.delivery_longitude)
        if latitude is None or longitude is None:
            raise serializers.ValidationError({
                'delivery_latitude': (
                    'Please select your delivery location before saving.'
                )
            })

        address = attrs.get('delivery_address', instance.delivery_address)
        if not (address or '').strip():
            raise serializers.ValidationError({
                'delivery_address': 'A delivery address is required.'
            })

        return attrs


# ==========================================
# MEET-UP LOCATION
# ==========================================

class MeetupCoordinatesInputSerializer(serializers.Serializer):
    """A single GPS fix or confirmed pin sent by the buyer's app."""
    latitude = serializers.DecimalField(max_digits=12, decimal_places=8, coerce_to_string=False)
    longitude = serializers.DecimalField(max_digits=12, decimal_places=8, coerce_to_string=False)
    # Metres. Phones report a few metres to a few kilometres; anything beyond
    # 50 km is not a usable location at all.
    accuracy = serializers.FloatField(required=False, allow_null=True, min_value=0, max_value=50000)

    def validate(self, attrs):
        try:
            latitude, longitude = clean_coordinate_pair(
                attrs.get('latitude'), attrs.get('longitude'), allow_empty=False
            )
        except InvalidCoordinates as error:
            raise serializers.ValidationError({'latitude': str(error)})
        attrs['latitude'] = latitude
        attrs['longitude'] = longitude
        return attrs


class MeetupConfirmInputSerializer(MeetupCoordinatesInputSerializer):
    # Optional: start live sharing in the same tap as confirming the pin.
    share_live_location = serializers.BooleanField(required=False, default=False)


class MeetupSharingInputSerializer(serializers.Serializer):
    enabled = serializers.BooleanField()


def _iso(value):
    return value.isoformat() if value else None


def _coordinate(value):
    return None if value is None else str(value)


def meetup_location_payload(order, location, viewer_role, seller=None, now=None):
    """
    What one viewer may see of an order's meet-up location.

    The live location is included only while the buyer is sharing it and the
    order is still active. A seller never sees anything once the order has
    ended. Built by hand rather than with a ModelSerializer so no new model
    field can ever leak to a seller by default.
    """
    from django.utils import timezone

    now = now or timezone.now()
    order_active = order.status not in (Order.Status.COMPLETED, Order.Status.CANCELLED)
    visible = viewer_role == 'buyer' or order_active

    meetup_point = None
    live_location = None
    sharing = False
    expires_at = None

    if location is not None and visible:
        if location.meetup_location_confirmed and location.meetup_latitude is not None:
            meetup_point = {
                'latitude': _coordinate(location.meetup_latitude),
                'longitude': _coordinate(location.meetup_longitude),
                'accuracy': location.meetup_accuracy,
                'confirmed_at': _iso(location.meetup_confirmed_at),
            }
        sharing = bool(location.location_sharing_enabled and order_active)
        if sharing:
            expires_at = location.sharing_expires_at()
            if location.has_live_location:
                age = (now - location.location_updated_at).total_seconds() \
                    if location.location_updated_at else None
                live_location = {
                    'latitude': _coordinate(location.latitude),
                    'longitude': _coordinate(location.longitude),
                    'accuracy': location.accuracy,
                    'updated_at': _iso(location.location_updated_at),
                    'age_seconds': None if age is None else max(0, int(age)),
                    'is_stale': age is None or age > MeetupLocation.STALE_AFTER_SECONDS,
                }

    payload = {
        'order_id': order.id,
        'order_number': order.order_number,
        'order_status': order.status,
        'order_active': order_active,
        'viewer_role': viewer_role,
        'buyer_ready': bool(meetup_point),
        'meetup_location_confirmed': bool(meetup_point),
        'meetup_point': meetup_point,
        'location_sharing_enabled': sharing,
        'sharing_expires_at': _iso(expires_at),
        'live_location': live_location,
        'distance_from_store_km': None,
    }

    if viewer_role == 'seller' and seller is not None:
        target = live_location or meetup_point
        if target:
            payload['distance_from_store_km'] = straight_line_distance_km(
                seller.latitude,
                seller.longitude,
                Decimal(target['latitude']),
                Decimal(target['longitude']),
            )
    return payload
