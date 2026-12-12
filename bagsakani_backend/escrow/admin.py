from django import forms
from django.contrib import admin, messages

from accounts.roles import LedgerAdminMixin, MoneyAdminMixin, is_support
from django.shortcuts import redirect, render

from django.utils.html import format_html

from . import services, transfer
from .models import Dispute, OrderEscrow, Payment, Refund, WebhookEvent


class _ReferenceForm(forms.Form):
    reference = forms.CharField(max_length=64, label='GCash / bank reference you checked or sent')


class _ReasonForm(forms.Form):
    reference = forms.CharField(max_length=200, label='Why (the payer sees this)')


def _ask_reference(modeladmin, request, queryset, title, apply, form_class=_ReferenceForm):
    """A small form asking staff for the reference, then ``apply(obj, reference)`` for each row."""
    if 'apply' in request.POST:
        form = form_class(request.POST)
        if form.is_valid():
            n = 0
            for obj in queryset:
                try:
                    apply(obj, form.cleaned_data['reference'])
                    n += 1
                except (services.EscrowError, transfer.ProofError) as e:
                    modeladmin.message_user(request, f'{obj}: {e.message}', messages.ERROR)
            modeladmin.message_user(request, f'{n} done.', messages.SUCCESS)
            return redirect(request.get_full_path())
    else:
        form = form_class()
    return render(request, 'admin/escrow/reference_form.html', {
        'title': title, 'form': form, 'queryset': queryset, 'action': request.POST.get('action'),
        'opts': modeladmin.model._meta,
    })


class ReceiptWaitingFilter(admin.SimpleListFilter):
    title = 'receipt'
    parameter_name = 'receipt'

    def lookups(self, request, model_admin):
        return [('waiting', 'Receipt sent, waiting for staff'), ('none', 'No receipt yet')]

    def queryset(self, request, queryset):
        pending = queryset.filter(status=Payment.Status.PENDING, provider=Payment.Provider.MANUAL)
        if self.value() == 'waiting':
            return pending.filter(proof_submitted_at__isnull=False).order_by('proof_submitted_at')
        if self.value() == 'none':
            return pending.filter(proof_submitted_at__isnull=True)
        return queryset


class PaidToFilter(admin.SimpleListFilter):
    title = 'paid to'
    parameter_name = 'paid_to'

    def lookups(self, request, model_admin):
        return [('smartpath', 'SmartPath (Delivery subscription)'), ('bagsakani', 'BagsakAni')]

    def queryset(self, request, queryset):
        smartpath = queryset.filter(purpose=Payment.Purpose.SEAT, details__paid_to='smartpath')
        if self.value() == 'smartpath':
            return smartpath
        if self.value() == 'bagsakani':
            return queryset.exclude(pk__in=smartpath.values('pk'))
        return queryset


# SmartPath support's one money right (owner 2026-12-10): SmartPath Delivery
# subscription payments sent to SmartPath's own account. The services check
# every row (accounts.roles.can_confirm_payment); these are the actions it sees.
SUPPORT_PAYMENT_ACTIONS = ('confirm_receipt', 'reject_receipt')


@admin.register(Payment)
class PaymentAdmin(LedgerAdminMixin, MoneyAdminMixin, admin.ModelAdmin):
    list_display = ('reference', 'purpose', 'buyer', 'amount', 'status', 'provider', 'proof_reference',
                    'proof_submitted_at', 'receipt_link', 'paid_at', 'refunded_amount')
    list_filter = (ReceiptWaitingFilter, PaidToFilter, 'status', 'purpose', 'provider')
    search_fields = ('reference', 'checkout_id', 'provider_payment_id', 'manual_reference', 'proof_reference',
                     'buyer__email', 'seller__shop_name')
    raw_id_fields = ('buyer', 'order', 'hold', 'preorder', 'seller', 'seat', 'confirmed_by')
    readonly_fields = ('status', 'provider_payment_id', 'checkout_id', 'checkout_url', 'paid_at', 'refunded_amount',
                       'proof_reference', 'proof_submitted_at', 'receipt_link')
    actions = ['confirm_receipt', 'reject_receipt', 'confirm_by_hand', 'ask_paymongo']

    @admin.display(description='Receipt')
    def receipt_link(self, obj):
        if not obj.receipt:
            return '-'
        try:
            return format_html('<a href="{}" target="_blank" rel="noopener">open</a>', obj.receipt.url)
        except Exception:
            return 'stored'

    def has_confirm_permission(self, request):
        # Confirming a receipt moves money: staff who may change payments, or
        # SmartPath support for its seat payments (the services check every row).
        # View access alone is not enough.
        return request.user.has_perm('escrow.change_payment') or is_support(request.user)

    def get_actions(self, request):
        actions = super().get_actions(request)
        if is_support(request.user):
            every = admin.ModelAdmin.get_actions(self, request)
            actions.update({name: every[name] for name in SUPPORT_PAYMENT_ACTIONS if name in every})
        return actions

    @admin.action(permissions=['confirm'], description='I found the money in our account: confirm with the reference they sent')
    def confirm_receipt(self, request, queryset):
        n = 0
        for p in queryset.filter(status=Payment.Status.PENDING, proof_submitted_at__isnull=False):
            try:
                services.confirm_manually(p, request.user, p.proof_reference)
            except services.EscrowError as e:
                self.message_user(request, f'{p}: {e.message}', messages.ERROR)
                continue
            n += 1
        self.message_user(request, f'{n} confirmed. Only confirm what you saw arrive in the account, '
                                   'for the same amount.', messages.SUCCESS)

    @admin.action(permissions=['confirm'], description='I could not find this money: send the receipt back')
    def reject_receipt(self, request, queryset):
        return _ask_reference(self, request, queryset.filter(status=Payment.Status.PENDING,
                                                             proof_submitted_at__isnull=False),
                              'Receipts not accepted',
                              lambda p, why: transfer.reject_proof(p, request.user, why), form_class=_ReasonForm)

    @admin.action(description='Ask PayMongo again (pending payments)')
    def ask_paymongo(self, request, queryset):
        for p in queryset.filter(status=Payment.Status.PENDING):
            services.refresh_from_provider(p)
        self.message_user(request, 'Checked with PayMongo.', messages.INFO)

    @admin.action(permissions=['change'], description='Staff fallback: I checked the GCash receipt, confirm as paid')
    def confirm_by_hand(self, request, queryset):
        return _ask_reference(self, request, queryset.filter(status=Payment.Status.PENDING),
                              'Confirm payments by hand',
                              lambda p, ref: services.confirm_manually(p, request.user, ref))


@admin.register(OrderEscrow)
class OrderEscrowAdmin(LedgerAdminMixin, MoneyAdminMixin, admin.ModelAdmin):
    list_display = ('order', 'state', 'amount_paid', 'deposit_applied', 'released_amount', 'refunded_amount',
                    'release_after', 'released_at')
    list_filter = ('state',)
    search_fields = ('order__order_number',)
    raw_id_fields = ('order',)
    readonly_fields = [f.name for f in OrderEscrow._meta.fields if f.name not in ('note',)]


@admin.register(Refund)
class RefundAdmin(LedgerAdminMixin, MoneyAdminMixin, admin.ModelAdmin):
    list_display = ('created_at', 'buyer', 'amount', 'status', 'reason', 'provider_refund_id', 'staff_reference')
    list_filter = ('status',)
    search_fields = ('buyer__email', 'provider_refund_id', 'staff_reference', 'key')
    raw_id_fields = ('buyer', 'payment', 'order', 'done_by')
    actions = ['mark_sent_by_hand']

    @admin.action(permissions=['change'], description='I sent this refund by hand (GCash / bank)')
    def mark_sent_by_hand(self, request, queryset):
        return _ask_reference(self, request, queryset.exclude(status=Refund.Status.SUCCEEDED),
                              'Refunds sent by hand',
                              lambda r, ref: services.staff_mark_refund_sent(r, request.user, ref))


@admin.register(Dispute)
class DisputeAdmin(LedgerAdminMixin, MoneyAdminMixin, admin.ModelAdmin):
    ledger_editable = None  # its own readonly_fields: the decision is made by the actions
    list_display = ('created_at', 'order', 'buyer', 'reason', 'status', 'refund_amount', 'resolved_by')
    list_filter = ('status', 'reason')
    search_fields = ('order__order_number', 'buyer__email')
    raw_id_fields = ('order', 'buyer', 'resolved_by')
    readonly_fields = ('status', 'refund_amount', 'resolved_by', 'resolved_at')
    actions = ['uphold_full_refund', 'reject']

    @admin.action(permissions=['change'], description='Buyer was right: refund the goods, lower the farmer\'s reliability')
    def uphold_full_refund(self, request, queryset):
        for d in queryset.filter(status=Dispute.Status.OPEN):
            services.resolve_dispute(d, request.user, upheld=True, note='Upheld in admin')
        self.message_user(request, 'Upheld.', messages.SUCCESS)

    @admin.action(permissions=['change'], description='Not upheld: pay the farmer')
    def reject(self, request, queryset):
        for d in queryset.filter(status=Dispute.Status.OPEN):
            services.resolve_dispute(d, request.user, upheld=False, note='Not upheld in admin')
        self.message_user(request, 'Closed; the farmer is paid.', messages.SUCCESS)


@admin.register(WebhookEvent)
class WebhookEventAdmin(LedgerAdminMixin, MoneyAdminMixin, admin.ModelAdmin):
    list_display = ('received_at', 'event_type', 'event_id', 'result')
    list_filter = ('event_type',)
    search_fields = ('event_id',)
    readonly_fields = ('event_id', 'event_type', 'payload', 'result', 'received_at')
