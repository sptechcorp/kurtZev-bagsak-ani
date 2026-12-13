from django.contrib import admin, messages

from accounts.roles import LedgerAdminMixin, MoneyAdminMixin

from .models import (
    AbuseSignal, AgentEarning, AgentFarmerLink, BuyerProfile, DeliverySeatSubscription, DeviceSighting, MarketSettings,
    NoShowEvent, OnboardingAgent, PickupPoint, PickupPointParcel, ReliabilityEvent, SellerBalanceEntry,
    SellerPause, SellerTaxProfile, StarterItem, StoreBoost, TrustLevelRule, WoWFundEntry,
)


@admin.register(MarketSettings)
class MarketSettingsAdmin(MoneyAdminMixin, admin.ModelAdmin):
    fieldsets = (
        ('Money', {'fields': ('seller_commission_percent', 'rider_commission_percent',
                               'suki_min_completed_orders', 'suki_commission_percent',
                               'own_vehicle_delivery_commission_percent',
                               'weight_over_tolerance_percent',
                               'delivery_referral_fee_fixed', 'delivery_referral_fee_percent',
                               'delivery_payment_share_percent',
                               'buyer_platform_fee', 'min_commission_per_order')}),
        ('BIR RR 16-2023 Withholding (OFF until accountant confirms)', {
            'fields': ('withholding_enabled', 'withholding_rate_percent',
                       'withholding_half_base_percent', 'withholding_exempt_annual_limit'),
        }),
        ('SmartPath Women Membership & Delivery Seats', {
            'fields': ('women_discount_basic_percent', 'women_discount_bastante_percent',
                       'women_discount_galante_percent', 'women_discount_senior_percent',
                       'women_wowfund_share_percent', 'delivery_seat_monthly_fee',
                       'enforce_member_or_subscribed_delivery'),
        }),
        ('What BagsakAni pays SmartPath (super admin only)', {
            'fields': ('smartpath_share_percent', 'smartpath_monthly_minimum', 'smartpath_share_from',
                       'smartpath_pay_to_note'),
            'description': 'Owner 2026-12-10: 2% of goods sold, at least PHP 5,000 a month, from January 2027; '
                           'no retainer, no Women-town fee. Farmer own-vehicle seat fees are SmartPath\'s, on top. '
                           'The bill is under SmartPath bill.',
        }),
        ('Managed by SmartPath (SmartPath staff run a farm\'s store)', {
            'fields': ('managed_service_enabled', 'managed_post_fee', 'managed_run_fee',
                       'managed_post_monthly_changes'),
        }),
        ('Reservations', {'fields': ('hold_default_minutes', 'hold_max_hours', 'no_show_limit',
                                     'preorder_deposit_percent', 'buyer_cancel_forfeit_hours')}),
        ('Matching', {'fields': ('offer_response_minutes', 'max_sellers_per_need', 'seller_reach_km',
                                 'open_rider_reach_km', 'demand_radius_km')}),
        ('Matching score weights', {'fields': ('weight_distance', 'weight_fills_all', 'weight_reliability',
                                               'weight_freshness', 'weight_price', 'weight_fair_share')}),
        ('Payments held by BagsakAni', {'fields': ('online_payment_minutes', 'complaint_window_hours',
                                                    'hold_deposit_percent', 'hold_deposit_min',
                                                    'no_show_fee_percent')}),
        ('Buyer trust levels', {'fields': ('no_show_window_days', 'regular_min_completed', 'trusted_min_completed',
                                           'restricted_no_shows', 'blocked_no_shows')}),
        ('Farmer protection', {'fields': ('seller_pause_failures', 'seller_pause_days')}),
        ('Abuse signals (for staff only)', {'fields': ('abuse_accounts_per_device', 'abuse_far_first_order_km',
                                                       'abuse_cancels_per_day')}),
    )

    def has_add_permission(self, request):
        return not MarketSettings.objects.exists()

    SMARTPATH_TERMS = ('smartpath_share_percent', 'smartpath_monthly_minimum', 'smartpath_share_from',
                       'smartpath_pay_to_note')

    def get_readonly_fields(self, request, obj=None):
        # What BagsakAni pays SmartPath: only a BagsakAni super admin changes it.
        fields = list(super().get_readonly_fields(request, obj))
        if not request.user.is_superuser:
            fields += [f for f in self.SMARTPATH_TERMS if f not in fields]
        return fields

    def save_model(self, request, obj, form, change):
        super().save_model(request, obj, form, change)
        # Fees are written into the Seller Agreement; a change needs a new version.
        from django.contrib import messages
        from django.urls import reverse
        from django.utils.html import format_html

        from agreements.drafts import sync_from_settings

        draft = sync_from_settings(obj, request.user)
        if draft is not None:
            messages.warning(request, format_html(
                'These fees are written in the Seller Agreement. Draft version {} has the new numbers: '
                '<a href="{}">read and publish it</a>. Sellers accept it again before selling.',
                draft.version, reverse('admin:agreements_selleragreement_change', args=[draft.pk])))

    def has_delete_permission(self, request, obj=None):
        return False


@admin.register(BuyerProfile)
class BuyerProfileAdmin(admin.ModelAdmin):
    list_display = ('user', 'buyer_type', 'business_name', 'municipality', 'trust_level', 'no_show_count',
                    'business_verified', 'blocked')
    list_filter = ('buyer_type', 'blocked', 'business_verified', 'trust_override')
    search_fields = ('user__email', 'user__name', 'business_name')
    raw_id_fields = ('user',)
    actions = ['unblock_after_review']

    @admin.display(description='Trust level')
    def trust_level(self, obj):
        from .trust import trust_for

        return trust_for(obj.user).label

    @admin.action(permissions=['change'], description='Unblock after review (missed orders before today stop counting)')
    def unblock_after_review(self, request, queryset):
        from .trust import unblock

        for profile in queryset:
            unblock(profile, request.user)
        self.message_user(request, f'{queryset.count()} buyer(s) unblocked.', messages.SUCCESS)


@admin.register(TrustLevelRule)
class TrustLevelRuleAdmin(admin.ModelAdmin):
    list_display = ('level', 'may_order', 'cod_allowed', 'cod_limit', 'open_order_limit', 'hold_needs_deposit',
                    'others_need_prepay')
    list_editable = ('may_order', 'cod_allowed', 'cod_limit', 'open_order_limit', 'hold_needs_deposit',
                     'others_need_prepay')


@admin.register(NoShowEvent)
class NoShowEventAdmin(admin.ModelAdmin):
    list_display = ('buyer', 'kind', 'order', 'note', 'created_at')
    list_filter = ('kind',)
    search_fields = ('buyer__email', 'buyer__name', 'key')
    raw_id_fields = ('buyer', 'order')


@admin.register(SellerPause)
class SellerPauseAdmin(admin.ModelAdmin):
    list_display = ('seller', 'active', 'reason', 'created_at', 'reviewed_by', 'reviewed_at')
    list_filter = ('active',)
    raw_id_fields = ('seller', 'reviewed_by')
    actions = ['lift']

    @admin.action(permissions=['change'], description='Lift the pause (reviewed; listings show again)')
    def lift(self, request, queryset):
        from .sellers import lift_pause

        for pause in queryset.filter(active=True):
            lift_pause(pause, request.user, 'Reviewed in admin')
        self.message_user(request, 'Pause lifted.', messages.SUCCESS)


@admin.register(AbuseSignal)
class AbuseSignalAdmin(admin.ModelAdmin):
    """Things to look at. None of these blocks anyone by itself."""
    list_display = ('created_at', 'kind', 'user', 'detail', 'reviewed')
    list_filter = ('kind', 'reviewed')
    search_fields = ('user__email', 'user__name', 'key')
    raw_id_fields = ('user', 'reviewed_by')
    actions = ['mark_reviewed', 'confirm_prank_on_order']

    @admin.action(permissions=['change'], description='Mark reviewed (nothing wrong)')
    def mark_reviewed(self, request, queryset):
        queryset.update(reviewed=True, reviewed_by=request.user)

    @admin.action(permissions=['change'], description="Confirm prank: block the buyer, cancel the signal's order")
    def confirm_prank_on_order(self, request, queryset):
        from orders.models import Order

        from .noshow import NoShowError, confirm_prank

        done = 0
        for sig in queryset:
            order_id = (sig.detail or {}).get('order_id')
            order = Order.objects.filter(pk=order_id, user=sig.user).first() if order_id else None
            if order is None:
                continue
            try:
                confirm_prank(order, request.user)
            except NoShowError:
                continue
            sig.reviewed = True
            sig.reviewed_by = request.user
            sig.review_note = 'Prank confirmed'
            sig.save(update_fields=['reviewed', 'reviewed_by', 'review_note'])
            done += 1
        self.message_user(request, f'{done} prank order(s) confirmed.', messages.SUCCESS)


@admin.register(DeviceSighting)
class DeviceSightingAdmin(admin.ModelAdmin):
    list_display = ('device_hash', 'user', 'first_seen', 'last_seen')
    search_fields = ('device_hash', 'user__email')
    raw_id_fields = ('user',)


@admin.register(StarterItem)
class StarterItemAdmin(admin.ModelAdmin):
    list_display = ('buyer_type', 'commodity', 'quantity', 'unit', 'frequency', 'sort_order')
    list_filter = ('buyer_type',)
    list_editable = ('quantity', 'unit', 'frequency', 'sort_order')


@admin.register(ReliabilityEvent)
class ReliabilityEventAdmin(admin.ModelAdmin):
    list_display = ('seller', 'kind', 'note', 'created_at')
    list_filter = ('kind',)
    raw_id_fields = ('seller',)


@admin.register(SellerBalanceEntry)
class SellerBalanceEntryAdmin(LedgerAdminMixin, MoneyAdminMixin, admin.ModelAdmin):
    list_display = ('seller', 'kind', 'amount', 'order', 'note', 'created_at')
    list_filter = ('kind',)
    search_fields = ('seller__shop_name', 'idempotency_key')
    raw_id_fields = ('seller', 'order', 'created_by')

    def save_model(self, request, obj, form, change):
        if not obj.created_by_id:
            obj.created_by = request.user
        if not obj.idempotency_key:
            import uuid

            obj.idempotency_key = f'staff:{uuid.uuid4().hex}'
        super().save_model(request, obj, form, change)


@admin.register(SellerTaxProfile)
class SellerTaxProfileAdmin(MoneyAdminMixin, admin.ModelAdmin):
    list_display = ('seller', 'tin', 'sworn_declaration_year', 'updated_at')
    search_fields = ('seller__shop_name', 'tin')
    raw_id_fields = ('seller',)


@admin.register(PickupPoint)
class PickupPointAdmin(admin.ModelAdmin):
    list_display = ('name', 'kind', 'municipality', 'barangay', 'fee_per_parcel', 'schedule_label', 'is_active')
    list_filter = ('kind', 'is_active')
    search_fields = ('name', 'municipality', 'barangay')


@admin.register(PickupPointParcel)
class PickupPointParcelAdmin(admin.ModelAdmin):
    list_display = ('pickup_point', 'order', 'status', 'fee_earned', 'received_at', 'released_at')
    list_filter = ('status',)
    raw_id_fields = ('pickup_point', 'order')


@admin.register(OnboardingAgent)
class OnboardingAgentAdmin(MoneyAdminMixin, admin.ModelAdmin):
    list_display = ('name', 'code', 'phone', 'first_sale_bonus', 'sales_share_percent', 'share_months', 'is_active')
    list_filter = ('is_active',)
    search_fields = ('name', 'code', 'phone')


@admin.register(AgentFarmerLink)
class AgentFarmerLinkAdmin(admin.ModelAdmin):
    list_display = ('agent', 'seller', 'linked_at', 'expires_at', 'first_sale_paid')
    raw_id_fields = ('agent', 'seller')


@admin.register(AgentEarning)
class AgentEarningAdmin(LedgerAdminMixin, MoneyAdminMixin, admin.ModelAdmin):
    list_display = ('agent', 'seller', 'order', 'kind', 'amount', 'created_at')
    list_filter = ('kind',)
    raw_id_fields = ('agent', 'seller', 'order')


@admin.register(StoreBoost)
class StoreBoostAdmin(MoneyAdminMixin, admin.ModelAdmin):
    list_display = ('seller', 'starts_at', 'ends_at', 'amount_paid', 'priority', 'is_active')
    list_filter = ('is_active',)
    raw_id_fields = ('seller',)


@admin.register(DeliverySeatSubscription)
class DeliverySeatSubscriptionAdmin(MoneyAdminMixin, admin.ModelAdmin):
    list_display = ('kind', 'seller', 'group_name', 'municipality', 'monthly_fee', 'paid_to', 'starts_at', 'ends_at',
                    'is_active')
    list_filter = ('kind', 'paid_to', 'is_active')
    search_fields = ('group_name', 'municipality', 'seller__shop_name', 'payment_reference')
    raw_id_fields = ('seller',)


@admin.register(WoWFundEntry)
class WoWFundEntryAdmin(LedgerAdminMixin, MoneyAdminMixin, admin.ModelAdmin):
    list_display = ('area_name', 'order', 'buyer', 'goods_amount', 'share_percent', 'amount', 'created_at')
    list_filter = ('area_name',)
    raw_id_fields = ('order', 'buyer')
