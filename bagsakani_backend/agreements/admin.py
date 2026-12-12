from django.contrib import admin, messages

from accounts.roles import MoneyAdminMixin
from django.core.exceptions import ValidationError

from .models import SellerAgreement, SellerAgreementAcceptance


@admin.register(SellerAgreement)
class SellerAgreementAdmin(MoneyAdminMixin, admin.ModelAdmin):
    """
    Write a new version as a draft, then publish it with the action. A
    published version is read-only: changing the agreement means adding a
    new version, so every acceptance keeps pointing at the text it accepted.
    """
    list_display = ('version', 'title', 'effective_date', 'is_published', 'requires_reacceptance',
                    'published_at', 'acceptance_count')
    list_filter = ('is_published', 'requires_reacceptance')
    search_fields = ('version', 'title')
    actions = ['publish_selected']
    readonly_fields = ('published_at', 'created_by', 'created_at', 'updated_at')
    fields = ('version', 'title', 'effective_date', 'requires_reacceptance', 'summary_of_changes', 'content',
              'is_published', 'published_at', 'created_by', 'created_at', 'updated_at')

    @admin.display(description='Acceptances')
    def acceptance_count(self, obj):
        return obj.acceptances.count()

    def get_readonly_fields(self, request, obj=None):
        if obj is not None and obj.is_published:
            return [f.name for f in obj._meta.fields]
        return self.readonly_fields

    def has_delete_permission(self, request, obj=None):
        if obj is not None and (obj.is_published or obj.acceptances.exists()):
            return False
        return super().has_delete_permission(request, obj)

    def save_model(self, request, obj, form, change):
        if not change:
            obj.created_by = request.user
        try:
            super().save_model(request, obj, form, change)
        except ValidationError as exc:
            self.message_user(request, '; '.join(exc.messages), messages.ERROR)

    @admin.action(permissions=['change'], description='Publish selected versions (sellers will be asked to accept)')
    def publish_selected(self, request, queryset):
        count = 0
        for agreement in queryset.filter(is_published=False):
            agreement.is_published = True
            agreement.save()
            count += 1
        self.message_user(request, f'Published {count} version(s).')


@admin.register(SellerAgreementAcceptance)
class SellerAgreementAcceptanceAdmin(admin.ModelAdmin):
    """Acceptance records are evidence: view only."""
    list_display = ('seller', 'agreement_version', 'status', 'accepted_at_manila', 'ip_address')
    list_filter = ('agreement_version', 'status')
    search_fields = ('seller__shop_name', 'seller__user__email', 'seller__id')
    date_hierarchy = 'accepted_at'

    def get_readonly_fields(self, request, obj=None):
        return [f.name for f in self.model._meta.fields]

    def has_add_permission(self, request):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False
