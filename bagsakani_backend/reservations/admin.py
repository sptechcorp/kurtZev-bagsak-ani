from django.contrib import admin, messages

from accounts.roles import MoneyAdminMixin
from django.utils import timezone

from . import services
from .models import HarvestOutcome, Hold, PreOrder


@admin.register(Hold)
class HoldAdmin(admin.ModelAdmin):
    list_display = ('id', 'buyer', 'product', 'quantity', 'status', 'hold_until', 'requires_payment', 'payment_verified')
    list_filter = ('status', 'requires_payment', 'payment_verified')
    raw_id_fields = ('buyer', 'product', 'order')


@admin.register(PreOrder)
class PreOrderAdmin(MoneyAdminMixin, admin.ModelAdmin):
    list_display = ('id', 'buyer', 'product', 'quantity', 'deposit_amount', 'status', 'payment_reference',
                    'refund_amount', 'refund_paid_at', 'expected_harvest_date')
    list_filter = ('status', 'expected_harvest_date')
    search_fields = ('payment_reference', 'refund_reference', 'buyer__email')
    raw_id_fields = ('buyer', 'product', 'order', 'deposit_verified_by')
    actions = ['verify_deposits', 'mark_refund_paid']

    @admin.action(permissions=['change'], description='Deposit received in GCash: hold it')
    def verify_deposits(self, request, queryset):
        ok = 0
        for p in queryset:
            try:
                services.verify_deposit(p, request.user)
                ok += 1
            except services.ReservationError as e:
                self.message_user(request, f'#{p.pk}: {e.message}', messages.WARNING)
        self.message_user(request, f'{ok} deposit(s) now held.')

    @admin.action(permissions=['change'], description='Refund paid to the buyer (set refund reference first)')
    def mark_refund_paid(self, request, queryset):
        n = queryset.filter(refund_amount__gt=0, refund_paid_at__isnull=True).exclude(refund_reference='').update(
            refund_paid_at=timezone.now())
        self.message_user(request, f'{n} refund(s) marked paid. Rows without a refund reference were skipped.')


@admin.register(HarvestOutcome)
class HarvestOutcomeAdmin(MoneyAdminMixin, admin.ModelAdmin):
    list_display = ('product', 'expected_harvest_date', 'result', 'actual_quantity', 'created_at')
    list_filter = ('result',)
    raw_id_fields = ('product',)
