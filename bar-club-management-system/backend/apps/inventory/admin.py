"""
Django admin configuration for inventory app.
"""

from django.contrib import admin
from .models import Inventory, StockMovement, StockRequest


@admin.register(Inventory)
class InventoryAdmin(admin.ModelAdmin):
    """Admin for Inventory model."""
    
    list_display = ['product', 'location_type', 'get_location', 'quantity', 'minimum_quantity', 'is_low_stock']
    list_filter = ['location_type', 'store', 'bar_till']
    search_fields = ['product__name', 'store__name', 'bar_till__name']
    readonly_fields = ['created_at', 'updated_at', 'is_low_stock']
    
    def get_location(self, obj):
        return obj.store if obj.location_type == 'STORE' else obj.bar_till
    get_location.short_description = 'Location'


@admin.register(StockMovement)
class StockMovementAdmin(admin.ModelAdmin):
    """Admin for StockMovement model."""
    
    list_display = ['product', 'movement_type', 'quantity', 'performed_by', 'created_at']
    list_filter = ['movement_type', 'created_at', 'from_store', 'to_store']
    search_fields = ['product__name', 'reason']
    readonly_fields = ['created_at']
    date_hierarchy = 'created_at'


@admin.register(StockRequest)
class StockRequestAdmin(admin.ModelAdmin):
    """Admin for StockRequest model."""
    
    list_display = ['bar_till', 'product', 'quantity_requested', 'status', 'requested_by', 'created_at']
    list_filter = ['status', 'bar_till', 'created_at']
    search_fields = ['product__name', 'bar_till__name']
    readonly_fields = ['created_at', 'reviewed_at', 'fulfilled_at']
    
    fieldsets = (
        (None, {'fields': ('bar_till', 'product', 'status')}),
        ('Quantities', {'fields': ('quantity_requested', 'quantity_approved')}),
        ('People', {'fields': ('requested_by', 'reviewed_by')}),
        ('Details', {'fields': ('rejection_reason', 'notes')}),
        ('Timestamps', {'fields': ('created_at', 'reviewed_at', 'fulfilled_at')}),
    )
