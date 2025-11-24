"""
Django admin configuration for security app.
"""

from django.contrib import admin
from .models import AuditLog, SuspiciousActivity


@admin.register(AuditLog)
class AuditLogAdmin(admin.ModelAdmin):
    """Admin for AuditLog model."""

    list_display = ['user_username', 'user_role', 'action', 'created_at', 'ip_address']
    list_filter = ['action', 'user_role', 'created_at']
    search_fields = ['user_username', 'description', 'ip_address']
    readonly_fields = ['user', 'user_username', 'user_role', 'action', 'description',
                       'content_type', 'object_id', 'old_values', 'new_values',
                       'ip_address', 'user_agent', 'created_at']
    date_hierarchy = 'created_at'

    fieldsets = (
        ('User Information', {'fields': ('user', 'user_username', 'user_role')}),
        ('Action Details', {'fields': ('action', 'description')}),
        ('Related Object', {'fields': ('content_type', 'object_id')}),
        ('Data Changes', {'fields': ('old_values', 'new_values')}),
        ('Request Metadata', {'fields': ('ip_address', 'user_agent')}),
        ('Timestamp', {'fields': ('created_at',)}),
    )

    def has_add_permission(self, request):
        """Disable manual creation of audit logs."""
        return False

    def has_delete_permission(self, request, obj=None):
        """Disable deletion of audit logs."""
        return False


@admin.register(SuspiciousActivity)
class SuspiciousActivityAdmin(admin.ModelAdmin):
    """Admin for SuspiciousActivity model."""

    list_display = ['activity_type', 'severity', 'status', 'user', 'bar_till', 'detected_at']
    list_filter = ['activity_type', 'severity', 'status', 'detected_at']
    search_fields = ['description', 'user__username', 'bar_till__name']
    readonly_fields = ['detected_at', 'reviewed_at', 'resolved_at']
    date_hierarchy = 'detected_at'

    fieldsets = (
        (None, {'fields': ('activity_type', 'severity', 'status')}),
        ('Involved Parties', {'fields': ('user', 'bar_till')}),
        ('Details', {'fields': ('description', 'evidence')}),
        ('Investigation', {'fields': ('investigated_by', 'investigation_notes', 'resolution')}),
        ('Timestamps', {'fields': ('detected_at', 'reviewed_at', 'resolved_at')}),
    )

    list_per_page = 50
