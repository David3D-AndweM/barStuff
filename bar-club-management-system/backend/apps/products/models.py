"""
Product and Category models for the Bar/Club Management System.
"""

from django.db import models
from django.utils.translation import gettext_lazy as _
from django.core.validators import MinValueValidator
from decimal import Decimal


class Category(models.Model):
    """
    Product category for organizing items.
    Examples: Beers, Spirits, Wines, Soft Drinks, Food
    """

    name = models.CharField(
        _('category name'),
        max_length=100,
        unique=True,
    )
    description = models.TextField(
        _('description'),
        blank=True,
    )
    
    # Parent category for hierarchical organization
    parent = models.ForeignKey(
        'self',
        on_delete=models.CASCADE,
        related_name='subcategories',
        blank=True,
        null=True,
        help_text=_('Parent category for hierarchical organization'),
    )

    # Display order
    order = models.PositiveIntegerField(
        _('display order'),
        default=0,
        help_text=_('Order in which categories are displayed'),
    )

    # Status
    is_active = models.BooleanField(_('active'), default=True)

    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)
    updated_at = models.DateTimeField(_('updated at'), auto_now=True)

    class Meta:
        verbose_name = _('category')
        verbose_name_plural = _('categories')
        ordering = ['order', 'name']

    def __str__(self):
        return self.name


class Product(models.Model):
    """
    Represents a sellable product (drinks, food, etc.).
    """

    # Basic Information
    name = models.CharField(
        _('product name'),
        max_length=200,
    )
    description = models.TextField(
        _('description'),
        blank=True,
    )
    
    # Category
    category = models.ForeignKey(
        Category,
        on_delete=models.PROTECT,
        related_name='products',
        help_text=_('Product category'),
    )

    # Pricing
    price = models.DecimalField(
        _('price'),
        max_digits=10,
        decimal_places=2,
        validators=[MinValueValidator(Decimal('0.01'))],
        help_text=_('Selling price'),
    )
    cost = models.DecimalField(
        _('cost'),
        max_digits=10,
        decimal_places=2,
        validators=[MinValueValidator(Decimal('0.00'))],
        default=Decimal('0.00'),
        help_text=_('Cost price for profit calculation'),
    )

    # Barcode
    barcode = models.CharField(
        _('barcode'),
        max_length=50,
        unique=True,
        blank=True,
        null=True,
        help_text=_('Product barcode for scanning'),
    )
    
    # SKU
    sku = models.CharField(
        _('SKU'),
        max_length=50,
        unique=True,
        blank=True,
        null=True,
        help_text=_('Stock Keeping Unit'),
    )

    # Image
    image = models.ImageField(
        _('product image'),
        upload_to='products/',
        blank=True,
        null=True,
    )

    # Status
    is_active = models.BooleanField(
        _('active'),
        default=True,
        help_text=_('Whether this product is available for sale'),
    )

    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)
    updated_at = models.DateTimeField(_('updated at'), auto_now=True)

    class Meta:
        verbose_name = _('product')
        verbose_name_plural = _('products')
        ordering = ['category', 'name']
        indexes = [
            models.Index(fields=['name']),
            models.Index(fields=['barcode']),
            models.Index(fields=['sku']),
            models.Index(fields=['category', 'is_active']),
        ]

    def __str__(self):
        return f"{self.name} - ${self.price}"

    @property
    def profit_margin(self):
        """Calculate profit margin percentage."""
        if self.cost > 0:
            return ((self.price - self.cost) / self.cost) * 100
        return 0
