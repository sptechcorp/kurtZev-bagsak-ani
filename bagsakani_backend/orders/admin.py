from django.contrib import admin
from django.core.exceptions import PermissionDenied

from accounts.roles import MoneyAdminMixin
from django.utils.translation import gettext_lazy as _

from admin_ui.display import model_status_badge

from .models import Order, OrderEvent, OrderItem


class OrderEventInline(admin.TabularInline):
    """Every step of the order, who did it and why (read only, for staff and support)."""
    model = OrderEvent
    extra = 0
    can_delete = False
    fields = ('at', 'kind', 'text', 'reason', 'who', 'delivery_id')
    readonly_fields = fields
    ordering = ('at', 'id')

    def has_add_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_view_permission(self, request, obj=None):
        return request.user.is_staff


class OrderItemInline(admin.TabularInline):
    """What the buyer ordered, as it was paid. Nobody adds, changes or removes lines here."""
    model = OrderItem
    extra = 0
    can_delete = False
    readonly_fields = ('product', 'seller', 'product_name', 'quantity', 'price', 'unit', 'total_price')

    def get_readonly_fields(self, request, obj=None):
        # Every line field is locked: price, weight, commission and the farmer's
        # share (seller_net) all feed what escrow pays out.
        names = [f.name for f in self.model._meta.concrete_fields if f.name not in ('id', 'order')]
        return tuple(dict.fromkeys(list(self.readonly_fields) + names))

    def has_add_permission(self, request, obj=None):
        return False


@admin.register(Order)
class OrderAdmin(MoneyAdminMixin, admin.ModelAdmin):
    list_display = (
        'order_number',
        'get_buyer_email',
        'status_badge',
        'payment_method',
        'total_amount',
        'created_at',
    )
    list_filter = ('status', 'payment_method', 'created_at')
    search_fields = ('order_number', 'user__email', 'user__name', 'recipient_name', 'recipient_phone')
    ordering = ('-created_at',)
    inlines = [OrderItemInline, OrderEventInline]
    change_form_template = 'admin/orders/order/change_form_steps.html'

    fieldsets = (
        (_('Order Identification'), {
            'fields': ('order_number', 'user', 'status', 'payment_method')
        }),
        (_('Financial Summary'), {
            'fields': ('subtotal', 'shipping_fee', 'total_amount')
        }),
        (_('Delivery Details'), {
            'fields': (
                'recipient_name', 'recipient_phone', 'delivery_address',
                'delivery_latitude', 'delivery_longitude',
                'delivery_notes', 'tracking_number',
            )
        }),
        (_('Timestamps'), {
            'fields': ('created_at', 'updated_at')
        }),
    )
    # Money and status are never typed in here. Saving an order as Completed
    # releases the held payment to the farmer (escrow/signals.py), so status
    # and totals move only through the buyer's, farmer's and rider's own steps,
    # the dispute actions in Escrow, or a super admin's "Do a step" (which
    # needs a reason and goes in the order history). Staff can still fix the
    # delivery details.
    LOCKED_FIELDS = (
        'order_number', 'user', 'status', 'payment_method',
        'subtotal', 'shipping_fee', 'total_amount',
    )
    readonly_fields = LOCKED_FIELDS + ('created_at', 'updated_at')

    def has_add_permission(self, request):
        # Orders come only from a buyer's checkout.
        return False

    def has_delete_permission(self, request, obj=None):
        # An order is money history: cancel it with "Do a step", never delete it.
        return False

    def save_model(self, request, obj, form, change):
        if change and obj.pk:
            before = Order.objects.filter(pk=obj.pk).values(*self.LOCKED_FIELDS).first() or {}
            for field in self.LOCKED_FIELDS:
                current = obj.user_id if field == 'user' else getattr(obj, field)
                if field in before and current != before[field]:
                    raise PermissionDenied('Order status and money cannot be changed on this page.')
        super().save_model(request, obj, form, change)

    @admin.display(description='Buyer Email', ordering='user__email')
    def get_buyer_email(self, obj):
        return obj.user.email

    @admin.display(description='Status', ordering='status')
    def status_badge(self, obj):
        return model_status_badge(obj)

    # -- Confirm-first delivery: Stuck page, history, super admin overrides --

    def get_urls(self):
        from django.urls import path

        own = [
            path('stuck/', self.admin_site.admin_view(self.stuck_view), name='orders_order_stuck'),
            path('<int:order_id>/override/', self.admin_site.admin_view(self.override_view),
                 name='orders_order_override'),
        ]
        return own + super().get_urls()

    def stuck_view(self, request):
        from django.urls import reverse
        from django.utils.html import format_html

        from admin_ui.reports import render_report
        from delivery_link import staff

        try:
            minutes = int(request.GET.get('minutes') or 0) or staff.stuck_minutes()
        except ValueError:
            minutes = staff.stuck_minutes()

        def contact(c):
            if not c.get('phone'):
                return c.get('name') or '-'
            return format_html('{}<br><a href="{}">Call</a> | <a href="{}">Text</a>', c.get('name') or c['phone'],
                               c['call'], c['text'])

        rows = []
        for r in staff.stuck(minutes=minutes):
            link = reverse('admin:orders_order_change', args=[r['order_id']])
            rows.append([format_html('<a href="{}">{}</a>', link, r['order_number']), r['step_text'],
                         f"{r['minutes']} min", r['shop_name'] or '-', contact(r['contacts']['buyer']),
                         contact(r['contacts']['farmer']), contact(r['contacts']['rider'])])
        return render_report(
            request, self.admin_site, title='Stuck orders',
            intro=(f'Orders whose step has not moved for {minutes} minutes or more, longest first. Call or text '
                   'from your own phone. Only a super admin can do a step for someone (open the order, then '
                   '"Do a step").'),
            sections=[{'columns': ['Order', 'Step', 'Waiting', 'Farm', 'Buyer', 'Farmer', 'Rider'], 'rows': rows}],
            filters=[{'name': 'minutes', 'label': 'Minutes', 'value': minutes}], guide_id='stuck')

    def override_view(self, request, order_id):
        from django.contrib import messages
        from django.shortcuts import get_object_or_404, redirect
        from django.template.response import TemplateResponse

        from delivery_link import staff

        order = get_object_or_404(Order, pk=order_id)
        if not request.user.is_superuser:
            messages.error(request, 'Only a super admin can do a step for someone. You can still call or text.')
            return redirect('admin:orders_order_change', order.pk)
        if request.method == 'POST':
            d = request.POST
            try:
                staff.override(request.user, order, d.get('action'), d.get('reason'), seller_id=d.get('seller_id'),
                               window_from=d.get('window_from'), window_to=d.get('window_to'),
                               rider_id=d.get('rider_id') or None, reference=d.get('reference') or '')
            except staff.OverrideError as exc:
                messages.error(request, exc.message)
            else:
                messages.success(request, 'Done. It is in the order history with your reason.')
                return redirect('admin:orders_order_change', order.pk)
        farms = [{'seller_id': c.get('seller_id'), 'label': f"{c.get('seller_id')}: {c.get('method')} "
                  f"({c.get('state') or '-'}) P{c.get('fee')}"} for c in order.delivery_choices or []]
        context = {**self.admin_site.each_context(request), 'title': f'Do a step for order {order.order_number}',
                   'order': order, 'actions': staff.ACTIONS, 'farms': farms, 'opts': self.model._meta}
        return TemplateResponse(request, 'admin/orders/order/override.html', context)
