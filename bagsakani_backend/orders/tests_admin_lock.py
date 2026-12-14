"""
Order admin page: nobody can type a new status or new totals.

Saving an order as Completed releases the held payment to the farmer, so a
staff member with "change order" (Customer Care) must not be able to do it
from the order page. Delivery details stay editable for support work.
"""
from decimal import Decimal

from django.db.models.fields.files import FieldFile

from django.contrib.admin.sites import site
from django.contrib.auth.models import Permission
from django.core.exceptions import PermissionDenied
from django.test import RequestFactory, TestCase
from django.urls import reverse

from accounts.models import User
from orders.admin import OrderAdmin
from orders.models import Order, OrderItem
from products.models import Product
from sellers.models import SellerProfile


class OrderAdminLockTests(TestCase):
    def setUp(self):
        farmer = User.objects.create_user(email='farmer@lock.test', password='x-123456789', name='Farmer')
        self.seller = SellerProfile.objects.create(user=farmer, shop_name='Lock Farm',
                                                   status=SellerProfile.Status.APPROVED)
        self.buyer = User.objects.create_user(email='buyer@lock.test', password='x-123456789', name='Buyer')
        product = Product.objects.create(seller=self.seller, name='Eggs', price=Decimal('8.00'),
                                         quantity=Decimal('50.00'), unit='piece')
        self.order = Order.objects.create(
            user=self.buyer, status=Order.Status.TO_SHIP, subtotal=Decimal('8.00'),
            shipping_fee=Decimal('0.00'), total_amount=Decimal('8.00'),
        )
        OrderItem.objects.create(order=self.order, product=product, seller=self.seller,
                                 product_name='Eggs', quantity=Decimal('1.00'), price=Decimal('8.00'), unit='piece')
        # Customer Care: staff with view and change on orders.
        self.care = User.objects.create_user(email='care@lock.test', password='x-123456789', name='Care',
                                             is_staff=True)
        for codename in ('view_order', 'change_order', 'add_order', 'delete_order'):
            self.care.user_permissions.add(Permission.objects.get(codename=codename,
                                                                  content_type__app_label='orders'))
        self.owner = User.objects.create_superuser(email='owner@lock.test', name='Owner', password='x-123456789')
        self.url = reverse('admin:orders_order_change', args=[self.order.pk])

    def _form_data(self, user):
        """Everything the change page would send back unchanged."""
        self.client.force_login(user)
        page = self.client.get(self.url)
        self.assertEqual(page.status_code, 200)
        data = {}
        for bf in page.context['adminform'].form:
            value = bf.value()
            if isinstance(value, FieldFile):
                continue  # file fields are left out, as a browser sends no file back
            data[bf.html_name] = '' if value is None else value
        for inline in page.context['inline_admin_formsets']:
            formset = inline.formset
            for bf in formset.management_form:
                data[bf.html_name] = bf.value()
            for form in formset.forms:
                for bf in form:
                    value = bf.value()
                    if value is not None and not isinstance(value, FieldFile):
                        data[bf.html_name] = value
        return data

    def test_status_and_totals_are_read_only_for_everyone(self):
        request = RequestFactory().get(self.url)
        model_admin = OrderAdmin(Order, site)
        for user in (self.care, self.owner):
            request.user = user
            locked = model_admin.get_readonly_fields(request, self.order)
            for field in ('status', 'payment_method', 'subtotal', 'shipping_fee', 'total_amount', 'user'):
                self.assertIn(field, locked)

    def test_care_cannot_complete_or_change_totals_but_can_fix_delivery_notes(self):
        data = self._form_data(self.care)
        self.assertNotIn('status', data)
        self.assertNotIn('total_amount', data)
        data.update({'status': Order.Status.COMPLETED, 'total_amount': '1.00', 'subtotal': '1.00',
                     'delivery_notes': 'Blue gate'})
        response = self.client.post(self.url, data)
        self.assertEqual(response.status_code, 302)
        self.order.refresh_from_db()
        self.assertEqual(self.order.status, Order.Status.TO_SHIP)
        self.assertEqual(self.order.total_amount, Decimal('8.00'))
        self.assertEqual(self.order.subtotal, Decimal('8.00'))
        self.assertIsNone(self.order.completed_at)
        self.assertEqual(self.order.delivery_notes, 'Blue gate')

    def test_super_admin_cannot_complete_from_the_page_either(self):
        data = self._form_data(self.owner)
        data['status'] = Order.Status.COMPLETED
        response = self.client.post(self.url, data)
        self.assertEqual(response.status_code, 302)
        self.order.refresh_from_db()
        self.assertEqual(self.order.status, Order.Status.TO_SHIP)

    def test_no_adding_or_deleting_orders_here(self):
        self.client.force_login(self.care)
        self.assertEqual(self.client.get(reverse('admin:orders_order_add')).status_code, 403)
        self.assertEqual(self.client.get(reverse('admin:orders_order_delete', args=[self.order.pk])).status_code,
                         403)
        self.client.force_login(self.owner)
        self.assertEqual(self.client.get(reverse('admin:orders_order_add')).status_code, 403)
        self.assertEqual(self.client.get(reverse('admin:orders_order_delete', args=[self.order.pk])).status_code,
                         403)
        self.assertTrue(Order.objects.filter(pk=self.order.pk).exists())

    def test_items_cannot_be_added_or_removed(self):
        data = self._form_data(self.care)
        self.assertFalse(any(k.endswith('-DELETE') for k in data))
        request = RequestFactory().get(self.url)
        request.user = self.care
        model_admin = OrderAdmin(Order, site)
        item_inline = model_admin.get_inline_instances(request, self.order)[0]
        self.assertFalse(item_inline.has_add_permission(request, self.order))
        locked = item_inline.get_readonly_fields(request, self.order)
        for field in ('price', 'quantity', 'seller_net', 'commission_amount', 'actual_weight',
                      'weight_adjustment_amount', 'scale_photo'):
            self.assertIn(field, locked)
        self.assertFalse(any(k.endswith('seller_net') or k.endswith('-price') for k in data))
        self.assertFalse(item_inline.has_delete_permission(request, self.order))

    def test_save_refuses_a_changed_status_even_if_the_form_is_bypassed(self):
        request = RequestFactory().post(self.url)
        request.user = self.care
        model_admin = OrderAdmin(Order, site)
        self.order.status = Order.Status.COMPLETED
        with self.assertRaises(PermissionDenied):
            model_admin.save_model(request, self.order, form=None, change=True)
        self.assertEqual(Order.objects.get(pk=self.order.pk).status, Order.Status.TO_SHIP)
