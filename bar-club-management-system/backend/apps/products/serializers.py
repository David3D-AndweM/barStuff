"""
Serializers for products app.
"""

from rest_framework import serializers
from .models import Category, Product


class CategorySerializer(serializers.ModelSerializer):
    """Serializer for Category model."""

    parent_name = serializers.CharField(source='parent.name', read_only=True, allow_null=True)
    subcategories = serializers.SerializerMethodField()

    class Meta:
        model = Category
        fields = [
            'id', 'name', 'description', 'parent', 'parent_name',
            'order', 'is_active', 'subcategories',
            'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']

    def get_subcategories(self, obj):
        """Get child categories."""
        subcats = obj.subcategories.filter(is_active=True)
        return CategoryListSerializer(subcats, many=True).data


class CategoryListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for category lists."""

    class Meta:
        model = Category
        fields = ['id', 'name', 'parent', 'order', 'is_active']
        read_only_fields = fields


class ProductSerializer(serializers.ModelSerializer):
    """Serializer for Product model."""

    category_name = serializers.CharField(source='category.name', read_only=True)
    profit_margin = serializers.DecimalField(
        max_digits=5,
        decimal_places=2,
        read_only=True
    )

    class Meta:
        model = Product
        fields = [
            'id', 'name', 'description', 'category', 'category_name',
            'price', 'cost', 'profit_margin', 'barcode', 'sku',
            'image', 'is_active', 'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'profit_margin', 'created_at', 'updated_at']


class ProductListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for product lists."""

    category_name = serializers.CharField(source='category.name', read_only=True)

    class Meta:
        model = Product
        fields = ['id', 'name', 'category_name', 'price', 'barcode', 'is_active']
        read_only_fields = fields
