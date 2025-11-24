"""
Serializers for inventory app.
"""

from rest_framework import serializers
from .models import Inventory, StockMovement, StockRequest


class InventorySerializer(serializers.ModelSerializer):
    """Serializer for Inventory model."""

    product_name = serializers.CharField(source='product.name', read_only=True)
    location_name = serializers.SerializerMethodField()
    is_low_stock = serializers.BooleanField(read_only=True)

    class Meta:
        model = Inventory
        fields = [
            'id', 'product', 'product_name', 'location_type',
            'store', 'bar_till', 'location_name', 'quantity',
            'minimum_quantity', 'is_low_stock',
            'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']

    def get_location_name(self, obj):
        """Get location name based on type."""
        if obj.location_type == 'STORE' and obj.store:
            return obj.store.name
        elif obj.location_type == 'BAR' and obj.bar_till:
            return obj.bar_till.name
        return None


class InventoryListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for inventory lists."""

    product_name = serializers.CharField(source='product.name', read_only=True)
    location_name = serializers.SerializerMethodField()

    class Meta:
        model = Inventory
        fields = ['id', 'product_name', 'location_name', 'quantity', 'is_low_stock']
        read_only_fields = fields

    def get_location_name(self, obj):
        """Get location name."""
        if obj.location_type == 'STORE' and obj.store:
            return obj.store.name
        elif obj.location_type == 'BAR' and obj.bar_till:
            return obj.bar_till.name
        return None


class StockMovementSerializer(serializers.ModelSerializer):
    """Serializer for StockMovement model."""

    product_name = serializers.CharField(source='product.name', read_only=True)
    performed_by_username = serializers.CharField(source='performed_by.username', read_only=True)
    from_store_name = serializers.CharField(source='from_store.name', read_only=True, allow_null=True)
    to_store_name = serializers.CharField(source='to_store.name', read_only=True, allow_null=True)
    from_bar_till_name = serializers.CharField(source='from_bar_till.name', read_only=True, allow_null=True)
    to_bar_till_name = serializers.CharField(source='to_bar_till.name', read_only=True, allow_null=True)

    class Meta:
        model = StockMovement
        fields = [
            'id', 'product', 'product_name', 'movement_type',
            'quantity', 'from_store', 'from_store_name',
            'to_store', 'to_store_name', 'from_bar_till',
            'from_bar_till_name', 'to_bar_till', 'to_bar_till_name',
            'reason', 'performed_by', 'performed_by_username',
            'created_at'
        ]
        read_only_fields = ['id', 'created_at']


class StockRequestSerializer(serializers.ModelSerializer):
    """Serializer for StockRequest model."""

    bar_till_name = serializers.CharField(source='bar_till.name', read_only=True)
    product_name = serializers.CharField(source='product.name', read_only=True)
    requested_by_username = serializers.CharField(source='requested_by.username', read_only=True)
    reviewed_by_username = serializers.CharField(source='reviewed_by.username', read_only=True, allow_null=True)

    class Meta:
        model = StockRequest
        fields = [
            'id', 'bar_till', 'bar_till_name', 'product', 'product_name',
            'quantity_requested', 'quantity_approved', 'status',
            'requested_by', 'requested_by_username', 'reviewed_by',
            'reviewed_by_username', 'rejection_reason', 'notes',
            'created_at', 'reviewed_at', 'fulfilled_at'
        ]
        read_only_fields = ['id', 'created_at', 'reviewed_at', 'fulfilled_at']
