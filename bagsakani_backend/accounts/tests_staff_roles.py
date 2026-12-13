"""Staff & roles page: only a super admin gives roles, and nobody else can raise their own rights."""
from django.contrib.auth.models import Group, Permission
from django.test import TestCase
from django.urls import reverse

from accounts.models import User
from accounts.roles import (
    CARE_GROUP, FINANCE_GROUP, RoleChangeRefused, set_staff_role, staff_role_key,
)


class StaffRoleRuleTests(TestCase):
    def setUp(self):
        self.owner = User.objects.create_superuser(email='owner@roles.test', name='Owner', password='x-123456789')
        self.person = User.objects.create_user(email='ana@roles.test', name='Ana', password='x-123456789')

    def test_super_admin_gives_exactly_one_role(self):
        set_staff_role(self.owner, self.person, 'finance')
        set_staff_role(self.owner, self.person, 'care')
        self.person.refresh_from_db()
        self.assertTrue(self.person.is_staff)
        self.assertEqual(staff_role_key(self.person), 'care')
        self.assertFalse(self.person.groups.filter(name=FINANCE_GROUP).exists())

    def test_removing_the_role_removes_admin_access(self):
        set_staff_role(self.owner, self.person, 'finance')
        set_staff_role(self.owner, self.person, '')
        self.person.refresh_from_db()
        self.assertFalse(self.person.is_staff)
        self.assertEqual(staff_role_key(self.person), '')

    def test_refusals(self):
        other_owner = User.objects.create_superuser(email='o2@roles.test', name='O2', password='x-123456789')
        care = User.objects.create_user(email='care@roles.test', name='Care', password='x-123456789', is_staff=True)
        care.groups.add(Group.objects.get_or_create(name=CARE_GROUP)[0])
        with self.assertRaises(RoleChangeRefused):
            set_staff_role(care, self.person, 'finance')       # not a super admin
        with self.assertRaises(RoleChangeRefused):
            set_staff_role(self.owner, self.owner, 'care')     # own account
        with self.assertRaises(RoleChangeRefused):
            set_staff_role(self.owner, other_owner, 'care')    # another super admin
        with self.assertRaises(RoleChangeRefused):
            set_staff_role(self.owner, self.person, 'boss')    # unknown role
        self.person.is_active = False
        self.person.save()
        with self.assertRaises(RoleChangeRefused):
            set_staff_role(self.owner, self.person, 'care')    # switched-off account


class StaffRolePageTests(TestCase):
    def setUp(self):
        self.owner = User.objects.create_superuser(email='owner@roles.test', name='Owner', password='x-123456789')
        self.person = User.objects.create_user(email='ana@roles.test', name='Ana', password='x-123456789')
        self.care = User.objects.create_user(email='care@roles.test', name='Care', password='x-123456789',
                                             is_staff=True)
        self.care.groups.add(Group.objects.get_or_create(name=CARE_GROUP)[0])
        for codename in ('view_user', 'change_user', 'add_user'):
            self.care.user_permissions.add(Permission.objects.get(codename=codename,
                                                                  content_type__app_label='accounts'))
        self.url = reverse('admin:accounts_user_staff_roles')

    def test_owner_adds_staff_by_email(self):
        self.client.force_login(self.owner)
        page = self.client.post(self.url, {'email': 'ANA@roles.test', 'role': 'finance'}, follow=True)
        self.assertEqual(page.status_code, 200)
        self.person.refresh_from_db()
        self.assertEqual(staff_role_key(self.person), 'finance')
        self.assertContains(page, 'Ana')

    def test_owner_changes_and_removes_a_role(self):
        self.client.force_login(self.owner)
        self.client.post(self.url, {'user_id': self.care.pk, 'role': 'onboarding'})
        self.assertEqual(staff_role_key(User.objects.get(pk=self.care.pk)), 'onboarding')
        self.client.post(self.url, {'user_id': self.care.pk, 'role': ''})
        self.assertEqual(staff_role_key(User.objects.get(pk=self.care.pk)), '')

    def test_unknown_email_changes_nothing(self):
        self.client.force_login(self.owner)
        page = self.client.post(self.url, {'email': 'nobody@roles.test', 'role': 'care'}, follow=True)
        self.assertEqual(page.status_code, 200)
        self.assertFalse(User.objects.filter(email='nobody@roles.test').exists())

    def test_staff_can_look_but_not_change(self):
        self.client.force_login(self.care)
        page = self.client.get(self.url)
        self.assertEqual(page.status_code, 200)
        self.assertNotContains(page, 'Add a staff member')
        self.client.post(self.url, {'user_id': self.person.pk, 'role': 'finance'})
        self.client.post(self.url, {'user_id': self.care.pk, 'role': 'finance'})
        self.assertEqual(staff_role_key(User.objects.get(pk=self.person.pk)), '')
        self.assertEqual(staff_role_key(User.objects.get(pk=self.care.pk)), 'care')


class NoSelfPromotionTests(TestCase):
    """Customer Care may edit customer accounts, never anyone's rights."""

    def setUp(self):
        self.owner = User.objects.create_superuser(email='owner@roles.test', name='Owner', password='x-123456789')
        self.care = User.objects.create_user(email='care@roles.test', name='Care', password='x-123456789',
                                             is_staff=True)
        for codename in ('view_user', 'change_user'):
            self.care.user_permissions.add(Permission.objects.get(codename=codename,
                                                                  content_type__app_label='accounts'))
        self.buyer = User.objects.create_user(email='buyer@roles.test', name='Buyer', password='x-123456789')

    def test_rights_fields_are_read_only_for_staff(self):
        self.client.force_login(self.care)
        url = reverse('admin:accounts_user_change', args=[self.care.pk])
        page = self.client.get(url)
        self.assertEqual(page.status_code, 200)
        form = page.context['adminform'].form
        for field in ('is_superuser', 'is_staff', 'groups', 'user_permissions'):
            self.assertNotIn(field, form.fields)

    def test_staff_cannot_change_a_super_admin_or_other_staff(self):
        finance = User.objects.create_user(email='fin2@roles.test', name='Fin', password='x-123456789', is_staff=True)
        self.client.force_login(self.care)
        for person in (self.owner, finance):
            url = reverse('admin:accounts_user_change', args=[person.pk])
            page = self.client.get(url)
            self.assertIn(page.status_code, (200, 302, 403))
            if page.status_code == 200:
                self.assertFalse(page.context['has_change_permission'])
            self.client.post(url, {'email': 'taken@roles.test', 'name': 'Taken'})
            person.refresh_from_db()
            self.assertNotEqual(person.email, 'taken@roles.test')

    def test_staff_can_still_edit_a_customer(self):
        self.client.force_login(self.care)
        page = self.client.get(reverse('admin:accounts_user_change', args=[self.buyer.pk]))
        self.assertEqual(page.status_code, 200)
        self.assertTrue(page.context['has_change_permission'])

    def test_staff_cannot_reset_a_staff_password(self):
        other = User.objects.create_user(email='fin@roles.test', name='Fin', password='x-123456789', is_staff=True)
        self.client.force_login(self.care)
        page = self.client.get(f'/admin/accounts/user/{other.pk}/password/')
        self.assertEqual(page.status_code, 403)
        page = self.client.get(f'/admin/accounts/user/{self.buyer.pk}/password/')
        self.assertEqual(page.status_code, 200)
