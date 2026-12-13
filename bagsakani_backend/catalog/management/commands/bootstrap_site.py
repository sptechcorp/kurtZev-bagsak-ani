"""
First-run setup, safe to run on every container start: each step only does
work that is missing. Started in the background by deploy/container_start.sh
so the server answers while it runs.

Super admin: when BAGSAKANI_SUPERADMIN_EMAIL is set and no such user exists,
one is created with no usable password. The BAGSAKANI_SUPERADMIN_PASSWORD
secret on the Worker is a TEMPORARY password: each new value is applied once
(whatever password the account had), and the account must choose its own on
the next sign-in (User.must_change_password). A salted one-way hash of the
value last applied is kept (accounts.AppliedSecret), so restarts with the same
secret change nothing and never overwrite the password the owner chose. To
reset the owner's password, put a different secret. Nothing secret is ever
printed.
"""
import os

from django.contrib.auth import get_user_model
from django.core.management import call_command
from django.core.management.base import BaseCommand


class Command(BaseCommand):
    help = 'Seed what is missing (catalogue, categories, PH geography, starter lists, super admin).'

    def handle(self, *args, **options):
        from catalog.models import Commodity
        from producers.models import Municipality

        # The admin account first: it is quick, and must not wait behind the
        # slow first-run seeds (a restart mid-seed would undo them and it).
        self._superadmin()
        self._support()
        self._staff_roles()
        call_command('seed_categories', stdout=self.stdout)
        if not Commodity.objects.exists():
            call_command('seed_commodities', stdout=self.stdout)
        if Municipality.objects.exclude(psgc_code='').count() < 1000:
            call_command('seed_municipalities', stdout=self.stdout)
        try:
            call_command('seed_starter_lists', stdout=self.stdout)
        except Exception as exc:  # noqa: BLE001 - starter lists are optional
            self.stdout.write(f'starter lists skipped: {exc}')
        self.stdout.write('bootstrap_site: done')

    def _superadmin(self):
        email = os.getenv('BAGSAKANI_SUPERADMIN_EMAIL', '').strip().lower()
        if not email:
            return
        User = get_user_model()
        user = User.objects.filter(email__iexact=email).first()
        if user is None:
            user = User(email=email, name='BagsakAni Admin', role='ADMIN', is_staff=True,
                        is_superuser=True, is_verified=True)
            user.set_unusable_password()
            user.save()
            self.stdout.write('super admin account created (no password yet)')
        elif not (user.is_staff and user.is_superuser):
            user.is_staff = user.is_superuser = True
            user.save(update_fields=['is_staff', 'is_superuser'])
        self._apply_temporary_password(user, os.getenv('BAGSAKANI_SUPERADMIN_PASSWORD', ''))

    def _apply_temporary_password(self, user, password):
        """Sets ``password`` as a temporary one, once per new secret value."""
        from django.contrib.auth.hashers import check_password, make_password
        from django.db import transaction

        from accounts.models import AppliedSecret

        if not password:
            return
        # The email is part of it, so the same secret for another account is new.
        value = f'{user.email}\n{password}'
        name = 'BAGSAKANI_SUPERADMIN_PASSWORD'
        with transaction.atomic():
            applied = AppliedSecret.objects.select_for_update().filter(name=name).first()
            if applied is not None and check_password(value, applied.fingerprint):
                return  # this secret was applied already; the owner may have changed the password since
            user.set_password(password)
            user.must_change_password = True
            user.save(update_fields=['password', 'must_change_password', 'updated_at'])
            AppliedSecret.objects.update_or_create(name=name, defaults={'fingerprint': make_password(value)})
        self.stdout.write('super admin password set from the Worker secret: a temporary one, '
                          'to be changed at the first sign-in (remove the secret now)')

    # Apps and models SmartPath support may only look at (money, rights, settings).
    _VIEW_ONLY_APPS = {
        'admin', 'auth', 'contenttypes', 'sessions', 'escrow', 'statements', 'subscriptions',
        'orders', 'agreements', 'payments', 'delivery_link', 'farmtools', 'managed',
        'smartpath_income',
    }
    _VIEW_ONLY_MODELS = {
        'accounts.emailverificationcode', 'producers.officestaff', 'producers.producersettings',
        'market.marketsettings', 'market.sellerbalanceentry', 'market.sellertaxprofile',
        'market.onboardingagent', 'market.agentearning', 'market.storeboost',
        'market.deliveryseatsubscription', 'market.wowfundentry', 'market.trustlevelrule',
        'reservations.preorder', 'reservations.harvestoutcome',
    }

    # Rights-bearing records only a super admin may add or change, whatever a role's app access.
    _SUPER_ADMIN_ONLY_MODELS = {'producers.officestaff'}

    def _support(self):
        from django.contrib.auth.models import Group, Permission

        from accounts.roles import SUPPORT_GROUP

        group, _ = Group.objects.get_or_create(name=SUPPORT_GROUP)
        wanted = []
        for perm in Permission.objects.select_related('content_type'):
            ct = perm.content_type
            action = perm.codename.split('_', 1)[0]
            key = f'{ct.app_label}.{ct.model}'
            if action == 'view':
                wanted.append(perm)
            elif action == 'delete':
                continue
            elif ct.app_label in self._VIEW_ONLY_APPS or key in self._VIEW_ONLY_MODELS:
                continue
            elif key == 'accounts.user' and action != 'change':
                continue  # help people, never make accounts (rights fields stay read-only too)
            elif action in ('add', 'change'):
                wanted.append(perm)
        # Managed by SmartPath: SmartPath support works on the farms that hired us.
        wanted += list(Permission.objects.filter(content_type__app_label='managed',
                                                 codename='managed_store_manager'))
        group.permissions.set(wanted)

        emails = [e.strip().lower() for e in os.getenv('BAGSAKANI_SUPPORT_EMAILS', '').split(',') if e.strip()]
        if not emails:
            return
        owner = os.getenv('BAGSAKANI_SUPERADMIN_EMAIL', '').strip().lower()
        User = get_user_model()
        for user in User.objects.filter(email__in=[e for e in emails if e != owner]):
            fields = []
            if not user.is_staff:
                user.is_staff = True
                fields.append('is_staff')
            if user.is_superuser:
                others = [u for u in User.objects.filter(is_superuser=True, is_active=True).exclude(pk=user.pk)
                          if u.has_usable_password()]
                if others:
                    user.is_superuser = False
                    fields.append('is_superuser')
                    self.stdout.write('a support account stopped being super admin')
                else:
                    self.stdout.write('support account kept as super admin: no other super admin can sign in yet')
            if fields:
                user.save(update_fields=fields)
            user.groups.add(group)

    def _staff_roles(self):
        """
        Seeds the three BagsakAni operational groups alongside 'SmartPath support':
          * Finance & Payments         confirm payments, refunds, payouts, statements, SmartPath bill
          * Customer Care              view orders/stuck/disputes/chat leaks, help buyers & farmers
          * Farmer Onboarding & Catalog approve farmers/docs, manage products, categories & prices
        Never grants delete permissions or staff-rights/settings edits.
        """
        from django.contrib.auth.models import Group, Permission

        from accounts.roles import CARE_GROUP, FINANCE_GROUP, ONBOARDING_GROUP

        all_perms = list(Permission.objects.select_related('content_type'))

        def grant(group_name, read_apps, write_apps, write_models=()):
            group, _ = Group.objects.get_or_create(name=group_name)
            wanted = []
            for perm in all_perms:
                ct = perm.content_type
                action = perm.codename.split('_', 1)[0]
                key = f'{ct.app_label}.{ct.model}'
                if action == 'delete':
                    continue
                if action == 'view' and (ct.app_label in read_apps or ct.app_label in write_apps or key in write_models):
                    wanted.append(perm)
                elif action in ('add', 'change') and key not in self._SUPER_ADMIN_ONLY_MODELS and (
                        ct.app_label in write_apps or key in write_models):
                    wanted.append(perm)
            group.permissions.set(wanted)

        # 1. Finance & Payments
        grant(
            FINANCE_GROUP,
            read_apps={'accounts', 'sellers', 'orders', 'products', 'market', 'reservations', 'delivery_link', 'agreements'},
            write_apps={'escrow', 'statements', 'payments', 'subscriptions', 'smartpath_income'},
            write_models={'market.sellerbalanceentry', 'market.sellertaxprofile', 'market.wowfundentry',
                          'market.deliveryseatsubscription'},
        )

        # 2. Customer Care
        grant(
            CARE_GROUP,
            read_apps={'accounts', 'sellers', 'orders', 'products', 'escrow', 'chat', 'delivery_link',
                       'reservations', 'matching', 'market', 'notifications', 'prices', 'producers'},
            write_apps={'chat', 'notifications'},
            write_models={'orders.order', 'market.abusesignal', 'market.noshowevent', 'accounts.user'},
        )

        # 3. Farmer Onboarding & Catalog
        grant(
            ONBOARDING_GROUP,
            read_apps={'accounts', 'orders', 'market', 'prices', 'producers', 'catalog'},
            write_apps={'sellers', 'seller_verification', 'products', 'catalog', 'prices', 'producers'},
            write_models={'market.sellerpause', 'market.onboardingagent'},
        )
