"""
Django admin configuration for sync app.
"""

from django.contrib import admin
from .models import SyncQueue, SyncLog


@admin.register(SyncQueue)
class SyncQueueAdmin(admin.ModelAdmin):
    """Admin for SyncQueue model."""

    list_display = ['entity_type', 'entity_id', 'status', 'device_id', 'bar_till', 'attempts', 'created_at']
    list_filter = ['status', 'entity_type', 'bar_till', 'created_at']
    search_fields = ['device_id', 'entity_id', 'error_message']
    readonly_fields = ['created_at', 'processed_at', 'completed_at']
    date_hierarchy = 'created_at'

    fieldsets = (
        ('Device Information', {'fields': ('device_id', 'bar_till')}),
        ('Entity', {'fields': ('entity_type', 'entity_id', 'data')}),
        ('Status', {'fields': ('status', 'attempts', 'error_message')}),
        ('Conflict Resolution', {'fields': ('conflict_details', 'resolved_by', 'resolution_strategy')}),
        ('Timestamps', {'fields': ('created_at', 'processed_at', 'completed_at')}),
    )

    actions = ['retry_failed_syncs', 'mark_as_completed']

    def retry_failed_syncs(self, request, queryset):
        """Retry failed sync items."""
        count = queryset.filter(status='FAILED').update(status='PENDING')
        self.message_user(request, f'{count} items marked for retry.')
    retry_failed_syncs.short_description = 'Retry failed syncs'

    def mark_as_completed(self, request, queryset):
        """Mark selected items as completed."""
        count = queryset.update(status='COMPLETED')
        self.message_user(request, f'{count} items marked as completed.')
    mark_as_completed.short_description = 'Mark as completed'


@admin.register(SyncLog)
class SyncLogAdmin(admin.ModelAdmin):
    """Admin for SyncLog model."""

    list_display = ['session_id', 'device_id', 'bar_till', 'items_sent', 'items_successful',
                    'items_failed', 'items_conflicted', 'started_at']
    list_filter = ['bar_till', 'started_at']
    search_fields = ['session_id', 'device_id', 'summary']
    readonly_fields = ['started_at', 'completed_at']
    date_hierarchy = 'started_at'

    fieldsets = (
        ('Session', {'fields': ('session_id', 'device_id', 'bar_till')}),
        ('Statistics', {'fields': ('items_sent', 'items_successful', 'items_failed', 'items_conflicted')}),
        ('Details', {'fields': ('duration_seconds', 'summary', 'errors')}),
        ('Timestamps', {'fields': ('started_at', 'completed_at')}),
    )
