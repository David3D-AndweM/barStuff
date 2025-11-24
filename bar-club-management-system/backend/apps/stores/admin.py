"""
Django admin configuration for stores app.
"""

from django.contrib import admin
from .models import Store, BarTill


@admin.register(Store)
class StoreAdmin(admin.ModelAdmin):
    """Admin for Store model."""
    
    list_display = ['name', 'owner', 'phone', 'is_active', 'created_at']
    list_filter = ['is_active', 'created_at', 'owner']
    search_fields = ['name', 'address', 'phone', 'email']
    readonly_fields = ['created_at', 'updated_at']
    
    fieldsets = (
        (None, {'fields': ('name', 'owner', 'is_active')}),
        ('Contact Information', {'fields': ('address', 'phone', 'email')}),
        ('Business Details', {'fields': ('tax_id',)}),
        ('Timestamps', {'fields': ('created_at', 'updated_at')}),
    )


@admin.register(BarTill)
class BarTillAdmin(admin.ModelAdmin):
    """Admin for BarTill model."""
    
    list_display = ['name', 'store', 'type', 'location', 'is_active', 'created_at']
    list_filter = ['type', 'is_active', 'store', 'created_at']
    search_fields = ['name', 'location', 'store__name']
    readonly_fields = ['created_at', 'updated_at']
    
    fieldsets = (
        (None, {'fields': ('name', 'store', 'type', 'is_active')}),
        ('Location & Hours', {'fields': ('location', 'opens_at', 'closes_at')}),
        ('Timestamps', {'fields': ('created_at', 'updated_at')}),
    )
