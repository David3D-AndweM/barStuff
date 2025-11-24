"""
Serializers for finance app.
"""

from rest_framework import serializers
from .models import CashUp, Expense, Receipt


class CashUpSerializer(serializers.ModelSerializer):
    """Serializer for CashUp model."""

    bar_till_name = serializers.CharField(source='bar_till.name', read_only=True)
    performed_by_username = serializers.CharField(source='performed_by.username', read_only=True)
    cash_variance = serializers.DecimalField(max_digits=10, decimal_places=2, read_only=True)
    expected_total = serializers.DecimalField(max_digits=10, decimal_places=2, read_only=True)
    actual_total = serializers.DecimalField(max_digits=10, decimal_places=2, read_only=True)
    total_variance = serializers.DecimalField(max_digits=10, decimal_places=2, read_only=True)
    variance_percentage = serializers.DecimalField(max_digits=5, decimal_places=2, read_only=True)

    class Meta:
        model = CashUp
        fields = [
            'id', 'bar_till', 'bar_till_name', 'date', 'shift_start',
            'shift_end', 'expected_cash', 'expected_mobile_money',
            'expected_card', 'expected_total', 'actual_cash',
            'actual_mobile_money', 'actual_card', 'actual_total',
            'cash_variance', 'total_variance', 'variance_percentage',
            'variance_reason', 'notes', 'performed_by',
            'performed_by_username', 'created_at', 'updated_at'
        ]
        read_only_fields = [
            'id', 'cash_variance', 'expected_total', 'actual_total',
            'total_variance', 'variance_percentage', 'created_at', 'updated_at'
        ]


class CashUpListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for cash-up lists."""

    bar_till_name = serializers.CharField(source='bar_till.name', read_only=True)
    performed_by_username = serializers.CharField(source='performed_by.username', read_only=True)

    class Meta:
        model = CashUp
        fields = [
            'id', 'bar_till_name', 'date', 'total_variance',
            'performed_by_username', 'created_at'
        ]
        read_only_fields = fields


class ExpenseSerializer(serializers.ModelSerializer):
    """Serializer for Expense model."""

    store_name = serializers.CharField(source='store.name', read_only=True)
    recorded_by_username = serializers.CharField(source='recorded_by.username', read_only=True)
    approved_by_username = serializers.CharField(source='approved_by.username', read_only=True, allow_null=True)

    class Meta:
        model = Expense
        fields = [
            'id', 'store', 'store_name', 'category', 'amount',
            'description', 'notes', 'receipt_number', 'receipt_image',
            'expense_date', 'is_approved', 'approved_by',
            'approved_by_username', 'recorded_by', 'recorded_by_username',
            'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']


class ExpenseListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for expense lists."""

    store_name = serializers.CharField(source='store.name', read_only=True)

    class Meta:
        model = Expense
        fields = [
            'id', 'store_name', 'category', 'amount',
            'description', 'is_approved', 'expense_date'
        ]
        read_only_fields = fields


class ReceiptSerializer(serializers.ModelSerializer):
    """Serializer for Receipt model."""

    order_number = serializers.CharField(source='order.order_number', read_only=True)

    class Meta:
        model = Receipt
        fields = [
            'id', 'order', 'order_number', 'receipt_number',
            'printed_count', 'created_at', 'last_printed_at'
        ]
        read_only_fields = ['id', 'receipt_number', 'created_at', 'last_printed_at']
