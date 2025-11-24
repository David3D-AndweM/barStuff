"""
Serializers for stores app.
"""

from rest_framework import serializers
from .models import Store, BarTill


class StoreSerializer(serializers.ModelSerializer):
    """Serializer for Store model."""

    owner_username = serializers.CharField(source='owner.username', read_only=True)

    class Meta:
        model = Store
        fields = [
            'id', 'name', 'owner', 'owner_username', 'address',
            'phone', 'email', 'tax_id', 'is_active',
            'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']


class StoreListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for store lists."""

    owner_username = serializers.CharField(source='owner.username', read_only=True)

    class Meta:
        model = Store
        fields = ['id', 'name', 'owner_username', 'is_active']
        read_only_fields = fields


class BarTillSerializer(serializers.ModelSerializer):
    """Serializer for BarTill model."""

    store_name = serializers.CharField(source='store.name', read_only=True)

    class Meta:
        model = BarTill
        fields = [
            'id', 'name', 'store', 'store_name', 'type',
            'location', 'opens_at', 'closes_at', 'is_active',
            'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']


class BarTillListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for bar/till lists."""

    store_name = serializers.CharField(source='store.name', read_only=True)

    class Meta:
        model = BarTill
        fields = ['id', 'name', 'store_name', 'type', 'is_active']
        read_only_fields = fields
