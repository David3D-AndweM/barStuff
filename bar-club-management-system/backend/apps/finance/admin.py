"""
Django admin configuration for finance app.
"""

from django.contrib import admin
from .models import CashUp, Expense, Receipt


@admin.register(CashUp)
class CashUpAdmin(admin.ModelAdmin):
    """Admin for CashUp model."""
    
    list_display = ['bar_till', 'date', 'expected_total', 'actual_total', 'total_variance', 'performed_by']
    list_filter = ['date', 'bar_till', 'performed_by']
    search_fields = ['bar_till__name', 'variance_reason']
    readonly_fields = ['cash_variance', 'expected_total', 'actual_total', 'total_variance', 
                       'variance_percentage', 'created_at', 'updated_at']
    date_hierarchy = 'date'
    
    fieldsets = (
        (None, {'fields': ('bar_till', 'date', 'performed_by')}),
        ('Shift', {'fields': ('shift_start', 'shift_end')}),
        ('Expected Amounts', {'fields': ('expected_cash', 'expected_mobile_money', 'expected_card', 'expected_total')}),
        ('Actual Amounts', {'fields': ('actual_cash', 'actual_mobile_money', 'actual_card', 'actual_total')}),
        ('Variance', {'fields': ('cash_variance', 'total_variance', 'variance_percentage', 'variance_reason')}),
        ('Additional', {'fields': ('notes',)}),
        ('Timestamps', {'fields': ('created_at', 'updated_at')}),
    )


@admin.register(Expense)
class ExpenseAdmin(admin.ModelAdmin):
    """Admin for Expense model."""
    
    list_display = ['store', 'category', 'amount', 'description', 'is_approved', 'expense_date']
    list_filter = ['category', 'is_approved', 'store', 'expense_date']
    search_fields = ['description', 'notes', 'receipt_number']
    readonly_fields = ['created_at', 'updated_at']
    date_hierarchy = 'expense_date'
    
    fieldsets = (
        (None, {'fields': ('store', 'category', 'amount', 'expense_date')}),
        ('Details', {'fields': ('description', 'notes')}),
        ('Receipt', {'fields': ('receipt_number', 'receipt_image')}),
        ('Approval', {'fields': ('is_approved', 'approved_by')}),
        ('People', {'fields': ('recorded_by',)}),
        ('Timestamps', {'fields': ('created_at', 'updated_at')}),
    )


@admin.register(Receipt)
class ReceiptAdmin(admin.ModelAdmin):
    """Admin for Receipt model."""
    
    list_display = ['receipt_number', 'order', 'printed_count', 'created_at']
    list_filter = ['created_at']
    search_fields = ['receipt_number', 'order__order_number']
    readonly_fields = ['created_at', 'last_printed_at']
