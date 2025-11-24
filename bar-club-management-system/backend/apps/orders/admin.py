"""
Django admin configuration for orders app.
"""

from django.contrib import admin
from .models import Order, OrderItem


class OrderItemInline(admin.TabularInline):
    """Inline admin for OrderItem."""
    model = OrderItem
    extra = 0
    readonly_fields = ['total']
    fields = ['product', 'quantity', 'unit_price', 'total', 'modifiers']


@admin.register(Order)
class OrderAdmin(admin.ModelAdmin):
    """Admin for Order model."""
    
    list_display = ['order_number', 'bar_till', 'waiter', 'status', 'total', 'created_at']
    list_filter = ['status', 'payment_method', 'bar_till', 'created_at']
    search_fields = ['order_number', 'customer_name', 'table_number']
    readonly_fields = ['order_number', 'created_at', 'updated_at', 'paid_at', 'voided_at']
    inlines = [OrderItemInline]
    
    fieldsets = (
        (None, {'fields': ('order_number', 'bar_till', 'waiter', 'status')}),
        ('Customer', {'fields': ('customer_name', 'table_number')}),
        ('Payment', {'fields': ('payment_method', 'payment_reference', 'paid_at')}),
        ('Amounts', {'fields': ('subtotal', 'tax', 'discount', 'total')}),
        ('Discount', {'fields': ('discount_reason', 'discount_approved_by')}),
        ('Void', {'fields': ('void_reason', 'voided_by', 'voided_at')}),
        ('Additional', {'fields': ('notes',)}),
        ('Timestamps', {'fields': ('created_at', 'updated_at')}),
    )


@admin.register(OrderItem)
class OrderItemAdmin(admin.ModelAdmin):
    """Admin for OrderItem model."""
    
    list_display = ['order', 'product', 'quantity', 'unit_price', 'total']
    list_filter = ['order__status', 'product__category']
    search_fields = ['order__order_number', 'product__name']
    readonly_fields = ['total', 'created_at', 'updated_at']
