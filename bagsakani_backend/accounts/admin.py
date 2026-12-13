from django.contrib import admin

admin.site.site_header = "BagsakAni Admin"
admin.site.site_title = "BagsakAni Admin"
admin.site.index_title = "Dashboard"
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin
from django.urls import reverse
from django.utils.translation import gettext_lazy as _

from .models import User
from .password_change import OwnPasswordChangeForm

# Header -> Change password: also ends "choose your own password" (accounts.password_change).
admin.site.password_change_form = OwnPasswordChangeForm


@admin.register(User)
class UserAdmin(BaseUserAdmin):
    """
    Admin configuration for custom User model.
    """
    list_display = (
        'email',
        'name',
        'phone',
        'phone_verified',
        'role',
        'is_verified',
        'is_active',
        'is_staff',
        'created_at',
    )
    list_filter = (
        'role',
        'is_verified',
        'phone_verified',
        'is_active',
        'is_staff',
        'is_superuser',
    )
    search_fields = ('email', 'name', 'phone')
    ordering = ('-created_at',)

    fieldsets = (
        (None, {'fields': ('email', 'password', 'must_change_password')}),
        (_('Personal info'), {'fields': ('name', 'phone', 'profile_image', 'role')}),
        # Staff tick "phone verified" after calling or meeting the person
        # (there is no paid SMS check). The time is filled in on save.
        (_('Phone verification'), {'fields': ('phone_verified', 'phone_verified_at')}),
        (_('Sign-in links'), {'fields': ('supabase_uid', 'firebase_uid')}),
        (
            _('Permissions'),
            {
                'fields': (
                    'is_active',
                    'is_verified',
                    'is_staff',
                    'is_superuser',
                    'groups',
                    'user_permissions',
                ),
            },
        ),
        (_('Important dates'), {'fields': ('last_login', 'created_at', 'updated_at')}),
    )

    # must_change_password is set only by bootstrap_site (the owner's
    # temporary password) and cleared when the person chooses their own.
    readonly_fields = (
        'created_at', 'updated_at', 'last_login', 'phone_verified_at', 'firebase_uid', 'supabase_uid',
        'must_change_password',
    )

    add_fieldsets = (
        (
            None,
            {
                'classes': ('wide',),
                'fields': ('email', 'name', 'role', 'phone', 'password1', 'password2'),
            },
        ),
    )

    # Only a super admin changes who has which rights. Everyone else who may
    # edit accounts (Customer Care, SmartPath support) helps people (name,
    # phone check, sign-in links) but cannot tick Staff, Super admin, groups or
    # permissions, or make an ADMIN account -- before 2026-12-12 Customer Care
    # could, which let them give themselves any role. Staff roles are given on
    # Admin > People > Staff & roles. Nobody but a super admin opens a super
    # admin's account.
    _RIGHTS = ('is_active', 'is_staff', 'is_superuser', 'groups', 'user_permissions', 'role', 'password')

    def get_readonly_fields(self, request, obj=None):
        fields = tuple(super().get_readonly_fields(request, obj))
        if not request.user.is_superuser:
            fields += tuple(f for f in self._RIGHTS if f not in fields)
        return fields

    def get_fieldsets(self, request, obj=None):
        fieldsets = super().get_fieldsets(request, obj)
        if obj is None and not request.user.is_superuser:
            # The add form: a new account is a plain buyer with no role.
            return ((None, {'classes': ('wide',), 'fields': ('email', 'name', 'phone', 'password1', 'password2')}),)
        return fieldsets

    def has_change_permission(self, request, obj=None):
        # Changing another staff member's account (their email, then "forgot
        # password") is taking it over: only a super admin may. Staff can still
        # open it read-only, and can edit their own name and phone.
        if obj is not None and not request.user.is_superuser and obj.pk != request.user.pk \
                and (obj.is_superuser or obj.is_staff):
            return False
        return super().has_change_permission(request, obj)

    def user_change_password(self, request, id, form_url=''):
        # Setting a staff member's password is taking over their account:
        # super admin only.
        from django.contrib.admin.utils import unquote
        from django.core.exceptions import PermissionDenied

        target = self.get_object(request, unquote(id))
        if target is not None and (target.is_staff or target.is_superuser) and not request.user.is_superuser:
            raise PermissionDenied
        return super().user_change_password(request, id, form_url)

    def get_urls(self):
        from django.urls import path

        own = [path('staff-roles/', self.admin_site.admin_view(self.staff_roles_view),
                    name='accounts_user_staff_roles')]
        return own + super().get_urls()

    def staff_roles_view(self, request):
        """Who works in BagsakAni Admin and in which role; a super admin
        changes a role here with one choice instead of ticking groups."""
        from django.contrib import messages
        from django.core.exceptions import PermissionDenied
        from django.db.models import Q
        from django.shortcuts import redirect
        from django.template.response import TemplateResponse

        from .roles import (ROLE_GROUPS, STAFF_ROLES, RoleChangeRefused, can_manage_roles, role_label,
                            set_staff_role, staff_role_key)

        if not self.has_view_permission(request):
            raise PermissionDenied
        manage = can_manage_roles(request.user)

        if request.method == 'POST':
            if not manage:
                messages.error(request, 'Only a super admin can give or remove staff roles.')
                return redirect('admin:accounts_user_staff_roles')
            key = (request.POST.get('role') or '').strip()
            email = (request.POST.get('email') or '').strip()
            if email:
                person = User.objects.filter(email__iexact=email).first()
                if person is None:
                    messages.error(request, f'No BagsakAni account uses {email}. Ask them to sign up in the app '
                                            'first, then add them here.')
                    return redirect('admin:accounts_user_staff_roles')
            else:
                person = User.objects.filter(pk=request.POST.get('user_id') or 0).first()
                if person is None:
                    messages.error(request, 'That account was not found.')
                    return redirect('admin:accounts_user_staff_roles')
            try:
                label = set_staff_role(request.user, person, key)
            except RoleChangeRefused as exc:
                messages.error(request, str(exc))
            else:
                self.log_change(request, person, f'Staff role: {label}')
                messages.success(request, f'{person.name or person.email}: {label}.')
            return redirect('admin:accounts_user_staff_roles')

        people = (User.objects.filter(Q(is_staff=True) | Q(is_superuser=True) | Q(groups__name__in=ROLE_GROUPS))
                  .distinct().order_by('-is_superuser', 'name', 'email').prefetch_related('groups'))
        rows = []
        for person in people:
            rows.append({
                'user': person,
                'label': role_label(person) or 'Admin access, no role',
                'key': staff_role_key(person),
                'editable': manage and not person.is_superuser and person.pk != request.user.pk,
                'url': reverse('admin:accounts_user_change', args=[person.pk]),
            })
        context = {
            **self.admin_site.each_context(request),
            'title': 'Staff & roles',
            'opts': self.model._meta,
            'rows': rows,
            'roles': [{'key': k, 'label': label, 'desc': desc} for k, _g, label, desc in STAFF_ROLES],
            'manage': manage,
        }
        return TemplateResponse(request, 'admin/accounts/user/staff_roles.html', context)

    def has_add_permission(self, request):
        from .roles import is_support

        return False if is_support(request.user) else super().has_add_permission(request)

    # A plain delete would CASCADE the person's orders away (Order.user), so
    # the trail behind payments and statements would vanish. Super admins use
    # the same deletion as the app instead: personal data removed, orders and
    # payment records kept, refused while an order is in progress.
    actions = ['remove_personal_data']

    def has_delete_permission(self, request, obj=None):
        return False

    def get_actions(self, request):
        actions = super().get_actions(request)
        actions.pop('delete_selected', None)
        if not request.user.is_superuser:
            actions.pop('remove_personal_data', None)
        return actions

    @admin.action(permissions=['change'], description='Remove personal data (keeps orders and payment records)')
    def remove_personal_data(self, request, queryset):
        from django.contrib import messages

        from .deletion import AccountDeletionRefused, check_can_delete, delete_account
        from django.contrib.admin.models import CHANGE, LogEntry

        if not request.user.is_superuser:
            self.message_user(request, 'Only a super admin can do this.', messages.ERROR)
            return
        done = 0
        for user in queryset:
            if user.pk == request.user.pk:
                self.message_user(request, 'You cannot remove your own account here.', messages.ERROR)
                continue
            try:
                check_can_delete(user, allow_staff=True)
                delete_account(user, by_superadmin=True)
                LogEntry.objects.log_actions(
                    user_id=request.user.pk, queryset=[user], action_flag=CHANGE,
                    change_message='Account removed by super admin (personal data removed, orders kept).',
                )
                done += 1
            except AccountDeletionRefused as exc:
                self.message_user(request, f'{user.email}: {exc.detail}', messages.WARNING)
        if done:
            self.message_user(request, f'Personal data removed for {done} account(s). Their orders and payments are kept.')

    def save_model(self, request, obj, form, change):
        from django.utils import timezone

        if 'phone_verified' in form.changed_data:
            if obj.phone_verified and obj.phone:
                obj.phone_verified_at = timezone.now()
            else:
                obj.phone_verified = False
                obj.phone_verified_at = None
        super().save_model(request, obj, form, change)
