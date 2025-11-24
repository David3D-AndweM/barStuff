"""
Django admin configuration for products app.
"""

from django.contrib import admin
from .models import Category, Product


@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    """Admin for Category model."""
    
    list_display = ['name', 'parent', 'order', 'is_active', 'created_at']
    list_filter = ['is_active', 'parent', 'created_at']
    search_fields = ['name', 'description']
    readonly_fields = ['created_at', 'updated_at']
    ordering = ['order', 'name']


@admin.register(Product)
class ProductAdmin(admin.ModelAdmin):
    """Admin for Product model."""
    
    list_display = ['name', 'category', 'price', 'cost', 'profit_margin', 'barcode', 'is_active']
    list_filter = ['category', 'is_active', 'created_at']
    search_fields = ['name', 'barcode', 'sku', 'description']
    readonly_fields = ['created_at', 'updated_at', 'profit_margin']
    
    fieldsets = (
        (None, {'fields': ('name', 'category', 'description', 'is_active')}),
        ('Pricing', {'fields': ('price', 'cost', 'profit_margin')}),
        ('Identification', {'fields': ('barcode', 'sku')}),
        ('Media', {'fields': ('image',)}),
        ('Timestamps', {'fields': ('created_at', 'updated_at')}),
    )
