from django.contrib import admin, messages
from django.core.exceptions import PermissionDenied
from django.shortcuts import get_object_or_404, redirect
from django.template.response import TemplateResponse
from django.urls import path, reverse
from django.utils.html import format_html
from django.utils.translation import gettext_lazy as _

from admin_ui.display import ACCEPT, REJECT, action_buttons, model_status_badge

from .models import SellerProfile

# What the bulk "Reject" action has always saved; the review page starts
# with it so a quick rejection reads the same as before.
DEFAULT_REJECTION_REASON = 'Application could not be verified. Please ensure your ID/permit is clearly legible.'


@admin.register(SellerProfile)
class SellerProfileAdmin(admin.ModelAdmin):
    """
    Admin configuration for SellerProfile model with 2-tier verification display,
    document image preview, and approval & rejection of applications -- per row
    (Approve / Reject buttons) or in bulk, both through the same confirmation
    page. ``SellerProfile.approve()`` / ``reject()`` stay the only code that
    changes an application's status.
    """
    list_display = (
        'shop_name',
        'get_user_email',
        'status_badge',
        'created_at',
        'document_thumbnail',
        'verification_doc_type',
        'id_or_permit_number',
        'seller_type',
        'owner_name',
        'phone',
        'identity_verified',
        'review_actions',
    )
    list_filter = ('status', 'identity_verified', 'seller_type', 'verification_doc_type', 'created_at')
    search_fields = (
        'shop_name',
        'owner_name',
        # id_or_permit_number is encrypted at rest, so it cannot be searched.
        'user__email',
        'user__name',
        'phone',
        'address'
    )
    ordering = ('-created_at',)
    # identity_verified changes only through the Seller Identity
    # Verification review (approve), which also records who and when.
    readonly_fields = ('created_at', 'updated_at', 'document_preview', 'identity_verified', 'identity_verified_at')

    fieldsets = (
        (_('Application & User Info'), {
            'fields': ('user', 'seller_type', 'shop_name', 'owner_name', 'produce_type', 'status')
        }),
        (_('Contact & Pickup Point'), {
            'fields': (
                'phone', 'address', 'latitude', 'longitude',
                'opening_time', 'closing_time', 'description', 'shop_image',
            )
        }),
        (_('2-Tier Verification Details'), {
            'fields': (
                'verification_doc_type',
                'id_or_permit_number',
                'verification_document',
                'document_preview',
            )
        }),
        (_('Admin Moderation Review'), {
            'fields': ('rejection_reason',)
        }),
        (_('Seller Identity Verification'), {
            'fields': ('identity_verified', 'identity_verified_at')
        }),
        (_('Timestamps'), {
            'fields': ('created_at', 'updated_at')
        }),
    )

    actions = ['approve_selected_sellers', 'reject_selected_sellers']

    @admin.display(description='User Email', ordering='user__email')
    def get_user_email(self, obj):
        return obj.user.email

    @admin.display(description='Status', ordering='status')
    def status_badge(self, obj):
        return model_status_badge(obj)

    @admin.display(description='Actions')
    def review_actions(self, obj):
        if obj.status != SellerProfile.Status.PENDING:
            return '-'
        return action_buttons(
            (reverse('admin:sellers_sellerprofile_approve', args=[obj.pk]), 'Approve', ACCEPT),
            (reverse('admin:sellers_sellerprofile_reject', args=[obj.pk]), 'Reject', REJECT),
        )

    @staticmethod
    def _document(obj):
        """(signed url, is_pdf) of the uploaded document, or (None, False)."""
        if not obj.verification_document:
            return None, False
        # Signed URL from the private bucket; expires after
        # SUPABASE_VERIFICATION_URL_EXPIRE_SECONDS, so it's only ever
        # rendered on these admin-only pages and never persisted.
        try:
            url = obj.verification_document.url
        except Exception:
            return None, False
        return url, obj.verification_document.name.lower().endswith('.pdf')

    @admin.display(description='Document Preview')
    def document_preview(self, obj):
        if not obj.verification_document:
            return format_html('<span class="ba-muted">{}</span>', 'No document uploaded')
        url, is_pdf = self._document(obj)
        if not url:
            return format_html('<span class="ba-muted">{}</span>', 'Document unavailable right now')
        if is_pdf:
            return format_html(
                '<a class="ba-btn ba-btn-sm btn-secondary" href="{}" target="_blank" rel="noopener">'
                'Open PDF document ↗</a>', url,
            )
        return format_html(
            '<a href="{0}" target="_blank" rel="noopener" class="ba-preview">'
            '<img src="{0}" alt="Verification document" /></a>'
            '<a href="{0}" target="_blank" rel="noopener">Open full size ↗</a>',
            url,
        )

    @admin.display(description='Doc Photo')
    def document_thumbnail(self, obj):
        url, is_pdf = self._document(obj)
        if not url:
            return '-'
        if is_pdf:
            return format_html('<a class="ba-thumb ba-thumb-pdf" href="{}" target="_blank" rel="noopener">PDF</a>', url)
        return format_html(
            '<a href="{0}" target="_blank" rel="noopener" class="ba-thumb" title="Open document">'
            '<img src="{0}" alt="Document" /></a>',
            url,
        )

    # ── Approve / reject (per row and bulk share one confirmation page) ──

    def get_urls(self):
        custom = [
            path('<int:pk>/approve/', self.admin_site.admin_view(self.approve_view),
                 name='sellers_sellerprofile_approve'),
            path('<int:pk>/reject/', self.admin_site.admin_view(self.reject_view),
                 name='sellers_sellerprofile_reject'),
        ]
        return custom + super().get_urls()

    def approve_view(self, request, pk):
        return self._review_view(request, pk, 'approve')

    def reject_view(self, request, pk):
        return self._review_view(request, pk, 'reject')

    def _review_view(self, request, pk, mode):
        if not self.has_change_permission(request):
            raise PermissionDenied
        profile = get_object_or_404(SellerProfile.objects.select_related('user'), pk=pk)
        if request.method == 'POST':
            if self._apply(request, [profile], mode):
                return redirect('admin:sellers_sellerprofile_changelist')
        return self._render_review(request, [profile], mode, form_action='')

    @admin.action(permissions=['change'], description=_('✓ Approve selected seller applications (Promote to SELLER)'))
    def approve_selected_sellers(self, request, queryset):
        return self._bulk(request, queryset, 'approve', 'approve_selected_sellers')

    @admin.action(permissions=['change'], description=_('✕ Reject selected seller applications'))
    def reject_selected_sellers(self, request, queryset):
        return self._bulk(request, queryset, 'reject', 'reject_selected_sellers')

    def _bulk(self, request, queryset, mode, action_name):
        profiles = list(queryset.select_related('user'))
        if request.POST.get('confirm') == 'yes' and self._apply(request, profiles, mode):
            return None  # back to the refreshed changelist
        return self._render_review(request, profiles, mode, action_name=action_name)

    def _apply(self, request, profiles, mode):
        """Approve or reject; False (with an error message) when the form is incomplete."""
        if mode == 'reject':
            reason = request.POST.get('rejection_reason', '').strip()
            if not reason:
                self.message_user(request, 'Unable to reject: enter a reason for the applicant.', messages.ERROR)
                return False
            from producers.services import record_admin_seller_rejection
            for profile in profiles:
                record_admin_seller_rejection(profile, request.user, reason)
                profile.reject(reason=reason)
            noun = 'Seller application' if len(profiles) == 1 else f'{len(profiles)} seller applications'
            self.message_user(request, f'{noun} rejected successfully.', messages.SUCCESS)
        else:
            from producers.services import record_admin_seller_approval
            for profile in profiles:
                # For a farmer, the admin acts as the backup producer reviewer (recorded).
                record_admin_seller_approval(profile, request.user)
                profile.approve()
            noun = 'Seller application' if len(profiles) == 1 else f'{len(profiles)} seller applications'
            self.message_user(
                request, f'{noun} approved successfully. User roles have been updated to SELLER.', messages.SUCCESS,
            )
        return True

    def _render_review(self, request, profiles, mode, form_action=None, action_name=None):
        items = []
        for profile in profiles:
            url, is_pdf = self._document(profile)
            items.append({
                'profile': profile,
                'status_badge': model_status_badge(profile),
                'document_url': url,
                'document_is_pdf': is_pdf,
            })
        context = {
            **self.admin_site.each_context(request),
            'title': f"{'Approve' if mode == 'approve' else 'Reject'} seller application{'s' if len(profiles) > 1 else ''}",
            'opts': self.model._meta,
            'mode': mode,
            'items': items,
            'action_name': action_name,
            'action_checkbox_name': admin.helpers.ACTION_CHECKBOX_NAME,
            'form_action': form_action,
            'default_reason': DEFAULT_REJECTION_REASON,
        }
        return TemplateResponse(request, 'admin/sellers/sellerprofile/review.html', context)


from .models import SellerLocation  # noqa: E402


@admin.register(SellerLocation)
class SellerLocationAdmin(admin.ModelAdmin):
    """Premium sellers' additional farms / pickup points (seller data only)."""
    list_display = ('name', 'seller', 'location_type', 'address', 'latitude', 'longitude', 'updated_at')
    list_filter = ('location_type',)
    search_fields = ('name', 'seller__shop_name', 'address')
    raw_id_fields = ('seller',)
