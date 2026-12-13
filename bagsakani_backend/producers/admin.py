from django.contrib import admin

from .models import (
    Barangay, LocalPriceReport, Municipality, OfficeStaff, ProducerSettings, ProducerVerification,
    ProducerVerificationEvent, Province, Region, RegistryEntry, RegistryImport,
)


@admin.register(Region)
class RegionAdmin(admin.ModelAdmin):
    list_display = ('code', 'name', 'psgc_release')


@admin.register(Province)
class ProvinceAdmin(admin.ModelAdmin):
    list_display = ('code', 'name', 'region', 'psgc_release')
    list_filter = ('region',)
    search_fields = ('name', 'code')


@admin.register(Municipality)
class MunicipalityAdmin(admin.ModelAdmin):
    list_display = ('name', 'province', 'psgc_code', 'kind', 'is_active')
    list_filter = ('psgc_region', 'kind', 'is_active')
    search_fields = ('name', 'psgc_code', 'province')
    raw_id_fields = ('psgc_region', 'psgc_province')


@admin.register(Barangay)
class BarangayAdmin(admin.ModelAdmin):
    list_display = ('name', 'code', 'municipality')
    search_fields = ('name', 'code')
    raw_id_fields = ('municipality',)


@admin.register(OfficeStaff)
class OfficeStaffAdmin(admin.ModelAdmin):
    list_display = ('user', 'level', 'scope_name', 'role', 'is_active', 'created_at')
    list_filter = ('is_active', 'level', 'role')
    raw_id_fields = ('user', 'invited_by', 'municipality', 'province', 'region')

    # Office staff (MAO/PAO/DA heads and officers) carry portal rights over farmers.
    # Only a super admin adds or changes them here; other staff may look.
    def has_add_permission(self, request):
        return request.user.is_active and request.user.is_superuser

    def has_change_permission(self, request, obj=None):
        return request.user.is_active and request.user.is_superuser


@admin.register(LocalPriceReport)
class LocalPriceReportAdmin(admin.ModelAdmin):
    list_display = ('observed_on', 'commodity', 'market_name', 'municipality', 'price_low', 'price_high', 'price_prevailing', 'unit')
    list_filter = ('observed_on',)
    raw_id_fields = ('municipality', 'commodity', 'reported_by')


class EventInline(admin.TabularInline):
    model = ProducerVerificationEvent
    extra = 0
    can_delete = False
    readonly_fields = ('created_at', 'actor', 'actor_role', 'action', 'from_status', 'to_status', 'note')

    def has_add_permission(self, request, obj=None):
        return False


@admin.register(ProducerVerification)
class ProducerVerificationAdmin(admin.ModelAdmin):
    """Read-only here: decisions go through /ops/producers/ so the history and seller status stay in step."""
    list_display = ('full_name', 'municipality', 'id_type', 'status', 'route', 'registry_match', 'submitted_at')
    list_filter = ('status', 'route', 'id_type', 'registry_match', 'municipality__province')
    search_fields = ('full_name', 'user__email', 'reference_last4')
    inlines = [EventInline]

    def has_change_permission(self, request, obj=None):
        return False

    def has_add_permission(self, request):
        return False


@admin.register(RegistryImport)
class RegistryImportAdmin(admin.ModelAdmin):
    list_display = ('created_at', 'municipality', 'registry_type', 'source', 'rows_total', 'rows_created', 'rows_updated')
    readonly_fields = [f.name for f in RegistryImport._meta.fields]


@admin.register(RegistryEntry)
class RegistryEntryAdmin(admin.ModelAdmin):
    list_display = ('full_name', 'registry_type', 'reference_number', 'barangay', 'municipality')
    list_filter = ('registry_type', 'municipality__province')
    search_fields = ('full_name', 'reference_number')


admin.site.register(ProducerSettings)
