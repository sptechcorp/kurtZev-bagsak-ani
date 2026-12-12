"""
Managed by SmartPath in Admin.

- "Managed stores" page: the farms that hired us. Opening one shows the photos
  he sent, what waits for his OK, what was done, and forms that go through
  services.act_for() (the farmer's own API views, as him, logged with your
  name). Nothing here writes his store directly.
- Charges: the monthly fee rows. Money: never deleted or typed over; paid by
  the farmer (pay to account, confirmed with "I found the money" on Payments).
- Actions, access, approvals: read only (the trail).
"""
from django.contrib import admin, messages
from django.shortcuts import get_object_or_404, redirect
from django.template.response import TemplateResponse
from django.urls import path, reverse
from django.utils import timezone

from accounts.roles import LedgerAdminMixin, MoneyAdminMixin, can_handle_money

from . import services
from .models import (ManagedAccess, ManagedAction, ManagedApproval, ManagedStore, ManagedStoreCharge,
                     ManagedSubmission)
from .services import ManagedDenied


class _ReadOnly(admin.ModelAdmin):
    def has_add_permission(self, request, *args):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False


@admin.register(ManagedStore)
class ManagedStoreAdmin(_ReadOnly):
    list_display = ('seller', 'plan', 'consent_on', 'stop_at_month_end', 'manager', 'started_at')
    list_filter = ('plan', 'consent_on')
    search_fields = ('seller__shop_name', 'seller__user__email')
    change_list_template = 'admin/managed/managedstore/change_list.html'

    def has_change_permission(self, request, obj=None):
        # Who manages the farm (main and backup) is the only thing staff set; consent is the farmer's.
        return services.can_manage(request.user)

    fields = ('seller', 'plan', 'consent_on', 'consent_at', 'paused_at', 'stop_at_month_end', 'manager',
              'backup_manager')
    readonly_fields = ('seller', 'plan', 'consent_on', 'consent_at', 'paused_at', 'stop_at_month_end')

    def get_urls(self):
        own = [
            path('work/', self.admin_site.admin_view(self.list_view), name='managed_managedstore_work'),
            path('work/<int:seller_id>/', self.admin_site.admin_view(self.store_view),
                 name='managed_managedstore_store'),
        ]
        return own + super().get_urls()

    def list_view(self, request):
        from admin_ui.reports import render_report
        from django.utils.html import format_html

        from .views import store_row

        if not services.can_manage(request.user):
            messages.error(request, 'Only SmartPath managers can open managed stores.')
            return redirect('admin:index')
        if not services.enabled():
            messages.warning(request, 'Managed by SmartPath is switched off (Market settings).')
        rows = []
        for store in ManagedStore.objects.select_related('seller', 'manager').order_by('seller__shop_name'):
            r = store_row(store)
            link = reverse('admin:managed_managedstore_store', args=[store.seller_id])
            state = 'Working' if r['active'] else ('Paused by the farmer' if not r['consent_on'] else 'Not paid yet')
            rows.append([format_html('<a href="{}">{}</a>', link, r['shop_name']), r['plan_name'], state,
                         r['new_photos'], r['waiting_for_farmer'], r['manager'] or '-'])
        return render_report(
            request, self.admin_site, title='Managed stores',
            intro=('Farms that hired Managed by SmartPath. You can work on a farm only while its month is paid and '
                   'the farmer has not paused it. Everything you do shows to the farmer with your name.'),
            sections=[{'columns': ['Farm', 'Plan', 'State', 'New photos', 'Waiting for his OK', 'Manager'],
                       'rows': rows}], guide_id='managed_stores')

    def store_view(self, request, seller_id):
        from products.models import Product
        from sellers.models import SellerProfile

        seller = get_object_or_404(SellerProfile, pk=seller_id)
        try:
            store = services.check_access(request.user, seller)
        except ManagedDenied as e:
            messages.error(request, e.message)
            return redirect('admin:managed_managedstore_work')
        if request.method == 'POST':
            self._post(request, seller)
            return redirect('admin:managed_managedstore_store', seller.pk)
        services.log_access(request.user, seller, 'Opened the store page in Admin')
        products = Product.objects.filter(seller=seller).order_by('-updated_at')[:60]
        orders = []
        if store.plan == 'run':
            from orders.models import Order

            orders = (Order.objects.filter(items__seller=seller)
                      .exclude(status__in=[Order.Status.COMPLETED, Order.Status.CANCELLED])
                      .distinct().order_by('-created_at')[:30])
        from products.models import Category

        return TemplateResponse(request, 'admin/managed/store.html', {
            **self.admin_site.each_context(request),
            'title': f'Managed store: {seller.shop_name}', 'seller': seller, 'store': store,
            'products': products, 'orders': orders,
            'categories': Category.objects.filter(is_active=True).order_by('name'),
            'submissions': ManagedSubmission.objects.filter(seller=seller).prefetch_related('photos')[:20],
            'approvals': ManagedApproval.objects.filter(seller=seller)[:20],
            'actions': ManagedAction.objects.filter(seller=seller)[:30],
            'opts': self.model._meta, 'guide_id': 'managed_store',
        })

    def _post(self, request, seller):
        d = request.POST
        what = d.get('do')
        host = request.get_host()
        try:
            if what == 'done':
                sub = get_object_or_404(ManagedSubmission, pk=d.get('submission_id'), seller=seller)
                sub.status, sub.handled_by, sub.handled_at = ManagedSubmission.Status.DONE, request.user, timezone.now()
                sub.save(update_fields=['status', 'handled_by', 'handled_at'])
                messages.success(request, 'Marked done.')
                return
            if what == 'add':
                data = {k: d.get(k) for k in ('name', 'price', 'quantity', 'unit', 'category_id', 'description',
                                              'harvest_date', 'condition_note') if d.get(k)}
                r = services.act_for(request.user, seller, 'POST', '/api/products/mine/', data,
                                     photo_ids=[int(x) for x in d.getlist('photo_ids') if x.isdigit()], host=host)
            elif what == 'change':
                data = {k: d.get(k) for k in ('price', 'quantity', 'unit', 'name') if d.get(k)}
                if d.get('is_available') in ('yes', 'no'):
                    data['is_available'] = d.get('is_available') == 'yes'
                r = services.act_for(request.user, seller, 'PATCH', f"/api/products/{int(d.get('product_id'))}/",
                                     data, expected_updated_at=d.get('updated_at'), host=host)
            elif what == 'stock':
                data = {'action': d.get('action'), 'quantity': d.get('quantity'), 'note': d.get('note') or ''}
                r = services.act_for(request.user, seller, 'POST', f"/api/farm/stock/{int(d.get('product_id'))}/",
                                     data, expected_updated_at=d.get('updated_at'), host=host)
            elif what == 'order':
                data = {'status': d.get('status')}
                r = services.act_for(request.user, seller, 'PATCH',
                                     f"/api/orders/seller/{int(d.get('order_id'))}/status/", data, host=host)
            else:
                messages.error(request, 'Unknown action.')
                return
        except ManagedDenied as e:
            messages.error(request, e.message)
            return
        except (TypeError, ValueError):
            messages.error(request, 'Check the numbers you typed.')
            return
        if r.approval is not None:
            messages.info(request, f'Sent to the farmer for his OK: {r.approval.summary}')
        elif r.status < 300:
            messages.success(request, 'Saved. The farmer sees it in his app with your name.')
        else:
            messages.error(request, f'Not saved: {services._error_text(r.data)}')


@admin.register(ManagedStoreCharge)
class ManagedStoreChargeAdmin(MoneyAdminMixin, LedgerAdminMixin, admin.ModelAdmin):
    list_display = ('seller', 'month', 'plan', 'amount', 'status', 'paid_at', 'payment')
    list_filter = ('status', 'plan', 'month')
    search_fields = ('seller__shop_name',)
    actions = ['waive']

    @admin.action(permissions=['change'], description='Waive this month (SmartPath made a mistake or gave it free)')
    def waive(self, request, queryset):
        if not can_handle_money(request.user):
            self.message_user(request, 'Only BagsakAni admins can waive a fee.', level=messages.ERROR)
            return
        n = queryset.filter(status=ManagedStoreCharge.Status.OWED).update(
            status=ManagedStoreCharge.Status.WAIVED, note=f'Waived by {request.user.email}')
        self.message_user(request, f'{n} month(s) waived.')


@admin.register(ManagedAction)
class ManagedActionAdmin(_ReadOnly):
    list_display = ('created_at', 'seller', 'actor_name', 'kind', 'summary', 'approved_by_seller')
    list_filter = ('kind', 'approved_by_seller')
    search_fields = ('seller__shop_name', 'actor_name', 'summary')


@admin.register(ManagedAccess)
class ManagedAccessAdmin(_ReadOnly):
    list_display = ('day', 'seller', 'actor_name', 'count', 'first_at', 'last_at', 'what')
    search_fields = ('seller__shop_name', 'actor_name')


@admin.register(ManagedApproval)
class ManagedApprovalAdmin(_ReadOnly):
    list_display = ('created_at', 'seller', 'actor_name', 'kind', 'summary', 'status', 'decided_at')
    list_filter = ('status', 'kind')


@admin.register(ManagedSubmission)
class ManagedSubmissionAdmin(_ReadOnly):
    list_display = ('created_at', 'seller', 'note', 'status', 'handled_by')
    list_filter = ('status',)
