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
