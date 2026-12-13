"""Admin actions that move money or change people need change rights; view access only looks."""
from django.contrib import admin
from django.contrib.auth.models import Group, Permission
from django.test import RequestFactory, TestCase

from accounts.models import User
from accounts.roles import SUPPORT_GROUP
from escrow.models import Dispute, Payment, Refund
from reservations.models import PreOrder


def _user(email, *perms, group=None):
    user = User.objects.create_user(email=email, name=email, password='x-123456789', is_staff=True)
    for app_codename in perms:
        app, codename = app_codename.split('.')
        user.user_permissions.add(Permission.objects.get(content_type__app_label=app, codename=codename))
    if group:
        user.groups.add(Group.objects.get_or_create(name=group)[0])
    return User.objects.get(pk=user.pk)


class ActionRightsTests(TestCase):
    def actions(self, model, user):
        request = RequestFactory().get('/admin/')
        request.user = user
        return set(admin.site._registry[model].get_actions(request))

    def test_view_only_staff_cannot_refund_or_decide_disputes(self):
        viewer = _user('care@a.test', 'escrow.view_dispute', 'escrow.view_refund', 'escrow.view_payment',
                       'reservations.view_preorder')
        self.assertFalse({'uphold_full_refund', 'reject'} & self.actions(Dispute, viewer))
        self.assertNotIn('mark_sent_by_hand', self.actions(Refund, viewer))
        self.assertFalse({'confirm_receipt', 'reject_receipt', 'confirm_by_hand'} & self.actions(Payment, viewer))
        self.assertFalse({'verify_deposits', 'mark_refund_paid'} & self.actions(PreOrder, viewer))

    def test_finance_keeps_its_actions(self):
        finance = _user('fin@a.test', 'escrow.view_dispute', 'escrow.change_dispute', 'escrow.view_refund',
                        'escrow.change_refund', 'escrow.view_payment', 'escrow.change_payment')
        self.assertTrue({'uphold_full_refund', 'reject'} <= self.actions(Dispute, finance))
        self.assertIn('mark_sent_by_hand', self.actions(Refund, finance))
        self.assertTrue({'confirm_receipt', 'reject_receipt', 'confirm_by_hand'} <= self.actions(Payment, finance))

    def test_smartpath_support_keeps_only_receipt_confirmation(self):
        support = _user('help@a.test', 'escrow.view_payment', 'escrow.view_dispute', group=SUPPORT_GROUP)
        payment_actions = self.actions(Payment, support)
        self.assertTrue({'confirm_receipt', 'reject_receipt'} <= payment_actions)
        self.assertNotIn('confirm_by_hand', payment_actions)
        self.assertFalse({'uphold_full_refund', 'reject'} & self.actions(Dispute, support))


class SuperAdminRemovesStaffTests(TestCase):
    """A super admin can remove a staff account from Admin, never the last super admin."""

    def setUp(self):
        from django.contrib.auth import get_user_model
        U = get_user_model()
        self.owner = U.objects.create_superuser(email='owner@example.com', name='Owner', password='pw-Owner-12345')
        self.staff = U.objects.create_user(email='staff@example.com', name='Staff', password='pw-Staff-12345',
                                           is_staff=True, role=U.Role.ADMIN)

    def test_staff_account_removed_and_loses_rights(self):
        from accounts.deletion import check_can_delete, delete_account, AccountDeletionRefused
        with self.assertRaises(AccountDeletionRefused):
            check_can_delete(self.staff)          # the app's own delete still refuses staff
        delete_account(self.staff, by_superadmin=True)
        self.staff.refresh_from_db()
        self.assertIsNotNone(self.staff.deleted_at)
        self.assertFalse(self.staff.is_staff)
        self.assertFalse(self.staff.is_active)

    def test_last_super_admin_is_kept(self):
        from accounts.deletion import check_can_delete, AccountDeletionRefused
        with self.assertRaises(AccountDeletionRefused):
            check_can_delete(self.owner, allow_staff=True)
