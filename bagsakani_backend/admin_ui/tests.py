"""
Admin UI: dashboard counts, shared badges / buttons, and the seller
application Approve / Reject pages (which reuse SellerProfile.approve/reject).
"""
from django.contrib.auth.models import Permission
from django.test import TestCase
from django.urls import reverse

from accounts.models import User
from sellers.admin import DEFAULT_REJECTION_REASON
from sellers.models import SellerProfile

from .display import ACCEPT, REJECT, action_buttons, status_badge


class DisplayHelperTests(TestCase):

    def test_badge_shows_text_and_a_tone(self):
        self.assertIn('status-pending', status_badge('PENDING', 'Pending'))
        self.assertIn('status-approved', status_badge('APPROVED', 'Approved'))
        self.assertIn('status-rejected', status_badge('REJECTED', 'Rejected'))
        self.assertIn('status-active', status_badge('ACTIVE', 'Active'))
        self.assertIn('status-neutral', status_badge('SOMETHING_NEW', 'Something new'))
        self.assertIn('>Pending<', status_badge('PENDING', 'Pending').replace('</span> ', '>'))
        self.assertEqual(status_badge(''), '-')

    def test_accept_comes_before_reject(self):
        html = action_buttons(('/a/', 'Approve', ACCEPT), ('/r/', 'Reject', REJECT), None)
        self.assertLess(html.index('btn-accept'), html.index('btn-reject'))
        self.assertIn('✓', html)
        self.assertIn('✕', html)
        self.assertEqual(action_buttons(None), '-')

    def test_label_is_escaped(self):
        self.assertNotIn('<script>', status_badge('PENDING', '<script>'))


class AdminTestBase(TestCase):

    def setUp(self):
        self.admin = User.objects.create_superuser(email='admin@ui.test', name='Admin', password='x')
        self.applicant = User.objects.create_user(
            email='farmer@ui.test', name='Farmer Juan', password='x', role=User.Role.BUYER,
        )
        self.profile = SellerProfile.objects.create(
            user=self.applicant, shop_name='Juan Farm', phone='09181234567', address='Lucban',
        )

    def staff(self, *codenames):
        user = User.objects.create_user(email=f'staff{len(codenames)}@ui.test', name='Staff', password='x',
                                        is_staff=True)
        for codename in codenames:
            user.user_permissions.add(Permission.objects.get(codename=codename))
        return User.objects.get(pk=user.pk)


class DashboardTests(AdminTestBase):

    def page(self, user=None):
        self.client.force_login(user or self.admin)
        return self.client.get(reverse('admin:index'))

    def card(self, page, group, label):
        return next(c for c in page.context[group] if c['label'] == label)

    def test_cards_count_real_rows_and_link_to_the_queue(self):
        page = self.page()

        self.assertEqual(page.status_code, 200)
        self.assertContains(page, 'Needs you')
        self.assertContains(page, 'Seller applications')
        self.assertContains(page, reverse('admin:sellers_sellerprofile_changelist') + '?status__exact=PENDING')
        self.assertEqual(self.card(page, 'queue', 'Seller applications')['count'], 1)
        self.assertEqual(self.card(page, 'queue', 'Seller applications')['tone'], 'attention')
        self.assertEqual(self.card(page, 'overview', 'Accounts')['count'], User.objects.count())

        self.profile.approve()
        page = self.page()
        card = self.card(page, 'queue', 'Seller applications')
        self.assertEqual((card['count'], card['tone']), (0, 'ok'))
        self.assertEqual(self.card(page, 'overview', 'Farmers selling')['count'], 1)

    def test_cards_follow_view_permissions(self):
        page = self.page(self.staff('view_sellerprofile'))

        self.assertEqual([c['label'] for c in page.context['queue']], ['Seller applications'])
        self.assertEqual([c['label'] for c in page.context['overview']], ['Farmers selling'])
        self.assertEqual(page.context['coverage'], [])
        self.assertEqual(page.context['links'], [])
        self.assertNotContains(page, 'Accounts')
        self.assertContains(page, 'Workspace by task')
        self.assertContains(page, 'Farmers &amp; Catalog')
        self.assertNotContains(page, 'Money &amp; Billing')

    def test_new_sections_and_verification_desk_links(self):
        page = self.page()
        for text in ('BagsakAni today', 'Farmers waiting for you', 'Open disputes', 'Refunds to send by hand',
                     'Possible scams to check', 'Marketplace', 'Coverage and prices', 'Towns open',
                     'Open towns with no MAO', 'DA prices', 'Farmer verification desk'):
            self.assertContains(page, text)
        self.assertContains(page, reverse('producers_ops:queue'))
        self.assertContains(page, reverse('producers_ops:registry'))
        # No price fetch has run yet: the price card says so.
        self.assertEqual(self.card(page, 'coverage', 'DA prices')['tone'], 'attention')

    def test_farmers_waiting_counts_the_backup_desk_only(self):
        from producers.models import Municipality, ProducerVerification as PV
        town = Municipality.objects.create(name='Dingle', province='Iloilo', psgc_code='0603016000', is_active=True)
        PV.objects.create(user=self.applicant, seller=self.profile, municipality=town,
                          route=PV.Route.ADMIN, status=PV.Status.SUBMITTED,
                          id_type=PV.IdType.RSBSA, full_name='Farmer Juan', barangay='Poblacion')
        page = self.page()
        self.assertEqual(self.card(page, 'queue', 'Farmers waiting for you')['count'], 1)
        self.assertEqual(self.card(page, 'queue', 'Farmers with their town office')['count'], 0)
        self.assertEqual(self.card(page, 'coverage', 'Open towns with no MAO')['count'], 1)

    def test_plan_cards_only_when_plans_are_on(self):
        with self.settings(SELLER_PLANS_ENABLED=False):
            page = self.page()
            self.assertNotContains(page, 'Seller plan payments')
            self.assertNotContains(page, 'Buyer plan payments')
        with self.settings(SELLER_PLANS_ENABLED=True):
            self.assertContains(self.page(), 'Seller plan payments')

    def test_sales_and_commission_this_month(self):
        from decimal import Decimal
        from orders.models import Order
        Order.objects.create(user=self.applicant, total_amount=Decimal('1000.00'),
                             commission_amount=Decimal('50.00'))
        Order.objects.create(user=self.applicant, total_amount=Decimal('400.00'),
                             commission_amount=Decimal('20.00'), status=Order.Status.CANCELLED)
        page = self.page()
        sales = next(c for c in page.context['overview'] if c['label'].startswith('Sales in'))
        commission = next(c for c in page.context['overview'] if c['label'].startswith('BagsakAni fees'))
        self.assertEqual((sales['value'], sales['count']), ('₱1,000', 1))
        self.assertEqual(commission['value'], '₱50.00')


class SellerApplicationReviewTests(AdminTestBase):

    def test_changelist_shows_badge_and_accept_reject_for_pending(self):
        self.client.force_login(self.admin)
        page = self.client.get(reverse('admin:sellers_sellerprofile_changelist'))

        self.assertContains(page, 'status-badge status-pending')
        self.assertContains(page, reverse('admin:sellers_sellerprofile_approve', args=[self.profile.pk]))
        self.assertContains(page, reverse('admin:sellers_sellerprofile_reject', args=[self.profile.pk]))

    def test_approve_page_confirms_then_promotes(self):
        self.client.force_login(self.admin)
        url = reverse('admin:sellers_sellerprofile_approve', args=[self.profile.pk])

        page = self.client.get(url)
        self.assertContains(page, 'Juan Farm')
        self.assertContains(page, 'data-confirm-title="Approve this application?"')
        self.profile.refresh_from_db()
        self.assertEqual(self.profile.status, SellerProfile.Status.PENDING)

        response = self.client.post(url, follow=True)
        self.assertRedirects(response, reverse('admin:sellers_sellerprofile_changelist'))
        self.assertContains(response, 'Seller application approved successfully.')
        self.profile.refresh_from_db()
        self.applicant.refresh_from_db()
        self.assertEqual(self.profile.status, SellerProfile.Status.APPROVED)
        self.assertEqual(self.applicant.role, User.Role.SELLER)

    def test_reject_needs_a_reason_and_saves_it(self):
        self.client.force_login(self.admin)
        url = reverse('admin:sellers_sellerprofile_reject', args=[self.profile.pk])

        page = self.client.get(url)
        self.assertContains(page, DEFAULT_REJECTION_REASON)  # prefilled, as the old bulk action saved
        self.assertContains(page, 'data-confirm-title="Reject this request?"')

        response = self.client.post(url, {'rejection_reason': '  '})
        self.assertEqual(response.status_code, 200)
        self.assertContains(response, 'Unable to reject')
        self.profile.refresh_from_db()
        self.assertEqual(self.profile.status, SellerProfile.Status.PENDING)

        self.client.post(url, {'rejection_reason': 'Permit photo is blurry.'})
        self.profile.refresh_from_db()
        self.assertEqual((self.profile.status, self.profile.rejection_reason),
                         (SellerProfile.Status.REJECTED, 'Permit photo is blurry.'))

    def test_bulk_actions_confirm_before_applying(self):
        self.client.force_login(self.admin)
        changelist = reverse('admin:sellers_sellerprofile_changelist')
        data = {'action': 'approve_selected_sellers', '_selected_action': [self.profile.pk]}

        page = self.client.post(changelist, data)
        self.assertContains(page, 'Approve seller application')
        self.profile.refresh_from_db()
        self.assertEqual(self.profile.status, SellerProfile.Status.PENDING)

        self.client.post(changelist, {**data, 'confirm': 'yes'})
        self.profile.refresh_from_db()
        self.assertEqual(self.profile.status, SellerProfile.Status.APPROVED)

    def test_bulk_reject_uses_the_confirmed_reason(self):
        self.client.force_login(self.admin)
        changelist = reverse('admin:sellers_sellerprofile_changelist')
        self.client.post(changelist, {
            'action': 'reject_selected_sellers', '_selected_action': [self.profile.pk],
            'confirm': 'yes', 'rejection_reason': DEFAULT_REJECTION_REASON,
        })
        self.profile.refresh_from_db()
        self.assertEqual((self.profile.status, self.profile.rejection_reason),
                         (SellerProfile.Status.REJECTED, DEFAULT_REJECTION_REASON))

    def test_view_only_staff_cannot_use_the_review_pages(self):
        self.client.force_login(self.staff('view_sellerprofile'))
        url = reverse('admin:sellers_sellerprofile_approve', args=[self.profile.pk])

        self.assertEqual(self.client.post(url).status_code, 403)
        self.profile.refresh_from_db()
        self.assertEqual(self.profile.status, SellerProfile.Status.PENDING)

    def test_non_staff_are_sent_to_login(self):
        self.client.force_login(self.applicant)
        url = reverse('admin:sellers_sellerprofile_approve', args=[self.profile.pk])

        self.assertEqual(self.client.post(url).status_code, 302)
        self.profile.refresh_from_db()
        self.assertEqual(self.profile.status, SellerProfile.Status.PENDING)


class HomeAndMenuTests(AdminTestBase):
    """The home page shows only queues with work as cards; the left menu is by task."""

    def test_only_waiting_queues_are_cards(self):
        self.client.force_login(self.admin)
        page = self.client.get(reverse('admin:index'))
        waiting = [c['label'] for c in page.context['queue_waiting']]
        clear = [c['label'] for c in page.context['queue_clear']]
        self.assertIn('Seller applications', waiting)
        self.assertNotIn('Seller applications', clear)
        self.profile.approve()
        page = self.client.get(reverse('admin:index'))
        self.assertNotIn('Seller applications', [c['label'] for c in page.context['queue_waiting']])
        self.assertIn('Seller applications', [c['label'] for c in page.context['queue_clear']])
        self.assertContains(page, 'Nothing waiting in')

    def test_menu_is_by_task_and_marks_the_page(self):
        self.client.force_login(self.admin)
        page = self.client.get(reverse('admin:accounts_user_staff_roles'))
        self.assertEqual(page.status_code, 200)
        self.assertContains(page, 'Home: what needs you')
        self.assertContains(page, 'All database tables')
        self.assertContains(page, 'id="nav-filter"')
        self.assertContains(page, 'aria-current="page">Staff &amp; roles</a>', html=False)

    def test_menu_follows_permissions(self):
        staff = self.staff('view_order')
        self.client.force_login(staff)
        page = self.client.get(reverse('admin:orders_order_changelist'))
        self.assertEqual(page.status_code, 200)
        self.assertNotContains(page, 'Staff &amp; roles')
