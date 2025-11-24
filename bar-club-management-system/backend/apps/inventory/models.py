"""
Inventory models for the Bar/Club Management System.
"""

from django.db import models
from django.utils.translation import gettext_lazy as _
from django.core.validators import MinValueValidator


class Inventory(models.Model):
    """
    Tracks stock levels at different locations (Store or Bar/Till).
    """

    class LocationType(models.TextChoices):
        STORE = 'STORE', _('Store')
        BAR_TILL = 'BAR_TILL', _('Bar/Till')

    product = models.ForeignKey(
        'products.Product',
        on_delete=models.CASCADE,
        related_name='inventory_records',
    )
    
    # Location can be either Store or Bar/Till
    location_type = models.CharField(
        _('location type'),
        max_length=10,
        choices=LocationType.choices,
    )
    
    store = models.ForeignKey(
        'stores.Store',
        on_delete=models.CASCADE,
        related_name='inventory',
        null=True,
        blank=True,
    )
    
    bar_till = models.ForeignKey(
        'stores.BarTill',
        on_delete=models.CASCADE,
        related_name='inventory',
        null=True,
        blank=True,
    )
    
    quantity = models.IntegerField(
        _('quantity'),
        default=0,
        help_text=_('Current stock level'),
    )
    
    minimum_quantity = models.PositiveIntegerField(
        _('minimum quantity'),
        default=0,
        help_text=_('Alert when stock falls below this level'),
    )
    
    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)
    updated_at = models.DateTimeField(_('updated at'), auto_now=True)

    class Meta:
        verbose_name = _('inventory')
        verbose_name_plural = _('inventory')
        unique_together = [
            ['product', 'store', 'location_type'],
            ['product', 'bar_till', 'location_type'],
        ]
        indexes = [
            models.Index(fields=['product', 'store']),
            models.Index(fields=['product', 'bar_till']),
            models.Index(fields=['location_type']),
        ]

    def __str__(self):
        location = self.store if self.location_type == 'STORE' else self.bar_till
        return f"{self.product.name} at {location}: {self.quantity}"

    @property
    def is_low_stock(self):
        """Check if stock is below minimum quantity."""
        return self.quantity <= self.minimum_quantity


class StockMovement(models.Model):
    """
    Records all stock movements (receiving, issuing, adjustments, etc.).
    """

    class MovementType(models.TextChoices):
        RECEIVE = 'RECEIVE', _('Receive from Supplier')
        ISSUE = 'ISSUE', _('Issue to Bar/Till')
        RETURN = 'RETURN', _('Return to Store')
        ADJUSTMENT = 'ADJUSTMENT', _('Adjustment')
        SALE = 'SALE', _('Sale/Order')
        WASTAGE = 'WASTAGE', _('Wastage')
        BREAKAGE = 'BREAKAGE', _('Breakage')
        EXPIRED = 'EXPIRED', _('Expired')
        THEFT = 'THEFT', _('Theft')

    product = models.ForeignKey(
        'products.Product',
        on_delete=models.PROTECT,
        related_name='stock_movements',
    )
    
    movement_type = models.CharField(
        _('movement type'),
        max_length=15,
        choices=MovementType.choices,
    )
    
    quantity = models.IntegerField(
        _('quantity'),
        help_text=_('Positive for additions, negative for reductions'),
    )
    
    # From Location (optional)
    from_store = models.ForeignKey(
        'stores.Store',
        on_delete=models.SET_NULL,
        related_name='stock_movements_from',
        null=True,
        blank=True,
    )
    from_bar_till = models.ForeignKey(
        'stores.BarTill',
        on_delete=models.SET_NULL,
        related_name='stock_movements_from',
        null=True,
        blank=True,
    )
    
    # To Location (optional)
    to_store = models.ForeignKey(
        'stores.Store',
        on_delete=models.SET_NULL,
        related_name='stock_movements_to',
        null=True,
        blank=True,
    )
    to_bar_till = models.ForeignKey(
        'stores.BarTill',
        on_delete=models.SET_NULL,
        related_name='stock_movements_to',
        null=True,
        blank=True,
    )
    
    # Related Order (for sales)
    order = models.ForeignKey(
        'orders.Order',
        on_delete=models.SET_NULL,
        related_name='stock_movements',
        null=True,
        blank=True,
    )
    
    # User who performed the movement
    performed_by = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        related_name='stock_movements',
        null=True,
    )
    
    reason = models.TextField(
        _('reason'),
        blank=True,
        help_text=_('Reason for movement (required for adjustments)'),
    )
    
    notes = models.TextField(
        _('notes'),
        blank=True,
    )
    
    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)

    class Meta:
        verbose_name = _('stock movement')
        verbose_name_plural = _('stock movements')
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['product', '-created_at']),
            models.Index(fields=['movement_type']),
            models.Index(fields=['-created_at']),
        ]

    def __str__(self):
        return f"{self.movement_type}: {self.product.name} ({self.quantity})"


class StockRequest(models.Model):
    """
    Request for stock from Bar/Till to Store.
    """

    class Status(models.TextChoices):
        PENDING = 'PENDING', _('Pending')
        APPROVED = 'APPROVED', _('Approved')
        REJECTED = 'REJECTED', _('Rejected')
        FULFILLED = 'FULFILLED', _('Fulfilled')

    bar_till = models.ForeignKey(
        'stores.BarTill',
        on_delete=models.CASCADE,
        related_name='stock_requests',
    )
    
    product = models.ForeignKey(
        'products.Product',
        on_delete=models.PROTECT,
        related_name='stock_requests',
    )
    
    quantity_requested = models.PositiveIntegerField(
        _('quantity requested'),
        validators=[MinValueValidator(1)],
    )
    
    quantity_approved = models.PositiveIntegerField(
        _('quantity approved'),
        null=True,
        blank=True,
    )
    
    status = models.CharField(
        _('status'),
        max_length=10,
        choices=Status.choices,
        default=Status.PENDING,
    )
    
    # Requested by
    requested_by = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        related_name='stock_requests_made',
        null=True,
    )
    
    # Approved/Rejected by
    reviewed_by = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        related_name='stock_requests_reviewed',
        null=True,
        blank=True,
        limit_choices_to={'role__in': ['OWNER', 'MANAGER']},
    )
    
    rejection_reason = models.TextField(
        _('rejection reason'),
        blank=True,
    )
    
    notes = models.TextField(
        _('notes'),
        blank=True,
    )
    
    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)
    reviewed_at = models.DateTimeField(_('reviewed at'), null=True, blank=True)
    fulfilled_at = models.DateTimeField(_('fulfilled at'), null=True, blank=True)

    class Meta:
        verbose_name = _('stock request')
        verbose_name_plural = _('stock requests')
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['status', '-created_at']),
            models.Index(fields=['bar_till', 'status']),
        ]

    def __str__(self):
        return f"Request: {self.product.name} x {self.quantity_requested} - {self.status}"
