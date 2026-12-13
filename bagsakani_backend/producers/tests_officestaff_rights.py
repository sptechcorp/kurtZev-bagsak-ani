"""Only a super admin adds or changes agriculture-office staff in the admin."""
from unittest import mock

from django.contrib import admin
from django.contrib.auth.models import Group, Permission
from django.core.management import call_command
from django.test import RequestFactory, TestCase

from accounts.models import User
from accounts.roles import CARE_GROUP, ONBOARDING_GROUP
from producers.models import OfficeStaff


def _staff(email, *perms):
    user = User.objects.create_user(email=email, name=email, password='x-123456789', is_staff=True)
    for app_codename in perms:
        app, codename = app_codename.split('.')
        user.user_permissions.add(Permission.objects.get(content_type__app_label=app, codename=codename))
    return User.objects.get(pk=user.pk)


class OfficeStaffAdminRightsTests(TestCase):
    def _request(self, user):
        request = RequestFactory().get('/admin/')
        request.user = user
        return request

    def test_staff_with_model_rights_can_only_look(self):
        staff = _staff('onb@a.test', 'producers.view_officestaff', 'producers.add_officestaff',
                       'producers.change_officestaff')
        model_admin = admin.site._registry[OfficeStaff]
        request = self._request(staff)
        self.assertTrue(model_admin.has_view_permission(request))
        self.assertFalse(model_admin.has_add_permission(request))
        self.assertFalse(model_admin.has_change_permission(request))

    def test_super_admin_can_add_and_change(self):
        boss = User.objects.create_superuser(email='boss@a.test', name='Boss', password='x-123456789')
        model_admin = admin.site._registry[OfficeStaff]
        request = self._request(boss)
        self.assertTrue(model_admin.has_add_permission(request))
        self.assertTrue(model_admin.has_change_permission(request))

    def test_role_groups_get_no_office_staff_write_rights(self):
        with mock.patch('catalog.management.commands.bootstrap_site.call_command'):
            call_command('bootstrap_site')
        for name in (ONBOARDING_GROUP, CARE_GROUP):
            codenames = set(Group.objects.get(name=name).permissions.filter(
                content_type__app_label='producers', content_type__model='officestaff',
            ).values_list('codename', flat=True))
            self.assertNotIn('add_officestaff', codenames, name)
            self.assertNotIn('change_officestaff', codenames, name)
        onboarding = set(Group.objects.get(name=ONBOARDING_GROUP).permissions.values_list('codename', flat=True))
        self.assertIn('change_producerverification', onboarding)
