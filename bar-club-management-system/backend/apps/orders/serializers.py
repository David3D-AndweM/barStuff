"""
Serializers for orders app.
"""

from rest_framework import serializers
from .models import Order, OrderItem
from apps.products.serializers import ProductListSerializer


class OrderItemSerializer(serializers.ModelSerializer):
    """Serializer for OrderItem model."""

    product_name = serializers.CharField(source='product.name', read_only=True)
    total = serializers.DecimalField(max_digits=10, decimal_places=2, read_only=True)

    class Meta:
        model = OrderItem
        fields = [
            'id', 'order', 'product', 'product_name', 'quantity',
            'unit_price', 'total', 'modifiers',
            'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'total', 'created_at', 'updated_at']


class OrderItemCreateSerializer(serializers.ModelSerializer):
    """Serializer for creating order items."""

    class Meta:
        model = OrderItem
        fields = ['product', 'quantity', 'unit_price', 'modifiers']


class OrderSerializer(serializers.ModelSerializer):
    """Serializer for Order model."""

    items = OrderItemSerializer(many=True, read_only=True)
    bar_till_name = serializers.CharField(source='bar_till.name', read_only=True)
    waiter_username = serializers.CharField(source='waiter.username', read_only=True, allow_null=True)

    class Meta:
        model = Order
        fields = [
            'id', 'order_number', 'bar_till', 'bar_till_name',
            'waiter', 'waiter_username', 'status', 'customer_name',
            'table_number', 'payment_method', 'payment_reference',
            'subtotal', 'tax', 'discount', 'discount_reason',
            'discount_approved_by', 'total', 'void_reason', 'voided_by',
            'notes', 'items', 'created_at', 'updated_at',
            'paid_at', 'voided_at'
        ]
        read_only_fields = [
            'id', 'order_number', 'created_at', 'updated_at',
            'paid_at', 'voided_at'
        ]


class OrderCreateSerializer(serializers.ModelSerializer):
    """Serializer for creating orders with items."""

    items = OrderItemCreateSerializer(many=True)

    class Meta:
        model = Order
        fields = [
            'bar_till', 'waiter', 'customer_name', 'table_number',
            'payment_method', 'payment_reference', 'subtotal', 'tax',
            'discount', 'discount_reason', 'discount_approved_by',
            'total', 'notes', 'items'
        ]

    def create(self, validated_data):
        """Create order with items."""
        items_data = validated_data.pop('items')
        order = Order.objects.create(**validated_data)

        for item_data in items_data:
            OrderItem.objects.create(order=order, **item_data)

        return order


class OrderListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for order lists."""

    bar_till_name = serializers.CharField(source='bar_till.name', read_only=True)
    waiter_username = serializers.CharField(source='waiter.username', read_only=True, allow_null=True)

    class Meta:
        model = Order
        fields = [
            'id', 'order_number', 'bar_till_name', 'waiter_username',
            'status', 'total', 'created_at'
        ]
        read_only_fields = fields
