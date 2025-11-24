"""
Order models for the Bar/Club Management System.
"""

from django.db import models
from django.utils.translation import gettext_lazy as _
from django.core.validators import MinValueValidator
from decimal import Decimal
import uuid


class Order(models.Model):
    """
    Represents a customer order.
    
    Can be created by:
    - Waiter (waiter-assisted order)
    - Bar/Till directly (direct customer order)
    """

    class Status(models.TextChoices):
        PENDING = 'PENDING', _('Pending')
        CONFIRMED = 'CONFIRMED', _('Confirmed')
        PAID = 'PAID', _('Paid')
        VOIDED = 'VOIDED', _('Voided')
        CANCELLED = 'CANCELLED', _('Cancelled')

    class PaymentMethod(models.TextChoices):
        CASH = 'CASH', _('Cash')
        MOBILE_MONEY = 'MOBILE', _('Mobile Money')
        CARD = 'CARD', _('Card')
        
    # Order Identification
    order_number = models.CharField(
        _('order number'),
        max_length=50,
        unique=True,
        editable=False,
        help_text=_('Auto-generated order number'),
    )
    
    # Location
    bar_till = models.ForeignKey(
        'stores.BarTill',
        on_delete=models.PROTECT,
        related_name='orders',
        help_text=_('Bar/till where order was placed'),
    )
    
    # Staff (optional - only for waiter-assisted orders)
    waiter = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        related_name='orders',
        null=True,
        blank=True,
        limit_choices_to={'role__in': ['WAITER', 'CASHIER']},
        help_text=_('Waiter who took the order (if applicable)'),
    )
    
    # Order Details
    status = models.CharField(
        _('status'),
        max_length=10,
        choices=Status.choices,
        default=Status.PENDING,
    )
    
    # Payment
    payment_method = models.CharField(
        _('payment method'),
        max_length=10,
        choices=PaymentMethod.choices,
        null=True,
        blank=True,
    )
    payment_reference = models.CharField(
        _('payment reference'),
        max_length=100,
        blank=True,
        help_text=_('Mobile money transaction ID or card reference'),
    )
    
    # Amounts
    subtotal = models.DecimalField(
        _('subtotal'),
        max_digits=10,
        decimal_places=2,
        default=Decimal('0.00'),
    )
    tax = models.DecimalField(
        _('tax'),
        max_digits=10,
        decimal_places=2,
        default=Decimal('0.00'),
    )
    discount = models.DecimalField(
        _('discount'),
        max_digits=10,
        decimal_places=2,
        default=Decimal('0.00'),
        validators=[MinValueValidator(Decimal('0.00'))],
    )
    total = models.DecimalField(
        _('total'),
        max_digits=10,
        decimal_places=2,
        default=Decimal('0.00'),
    )
    
    # Discount Details
    discount_reason = models.CharField(
        _('discount reason'),
        max_length=200,
        blank=True,
    )
    discount_approved_by = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        related_name='approved_discounts',
        null=True,
        blank=True,
        limit_choices_to={'role__in': ['OWNER', 'MANAGER']},
    )
    
    # Void Details
    void_reason = models.TextField(
        _('void reason'),
        blank=True,
    )
    voided_by = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        related_name='voided_orders',
        null=True,
        blank=True,
    )
    voided_at = models.DateTimeField(
        _('voided at'),
        null=True,
        blank=True,
    )
    
    # Customer Info (optional)
    customer_name = models.CharField(
        _('customer name'),
        max_length=200,
        blank=True,
    )
    table_number = models.CharField(
        _('table number'),
        max_length=20,
        blank=True,
    )
    
    # Notes
    notes = models.TextField(
        _('notes'),
        blank=True,
    )
    
    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)
    updated_at = models.DateTimeField(_('updated at'), auto_now=True)
    paid_at = models.DateTimeField(_('paid at'), null=True, blank=True)

    class Meta:
        verbose_name = _('order')
        verbose_name_plural = _('orders')
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['order_number']),
            models.Index(fields=['bar_till', 'created_at']),
            models.Index(fields=['waiter', 'created_at']),
            models.Index(fields=['status']),
            models.Index(fields=['-created_at']),
        ]

    def __str__(self):
        return f"Order {self.order_number} - {self.status}"

    def save(self, *args, **kwargs):
        if not self.order_number:
            # Generate unique order number
            self.order_number = self._generate_order_number()
        
        # Calculate total
        self.total = self.subtotal + self.tax - self.discount
        
        super().save(*args, **kwargs)

    def _generate_order_number(self):
        """Generate unique order number."""
        from django.utils import timezone
        now = timezone.now()
        prefix = f"ORD{now.strftime('%Y%m%d')}"
        unique_id = str(uuid.uuid4().hex[:6]).upper()
        return f"{prefix}-{unique_id}"

    def calculate_subtotal(self):
        """Calculate subtotal from order items."""
        self.subtotal = sum(item.total for item in self.items.all())
        return self.subtotal


class OrderItem(models.Model):
    """
    Individual item in an order.
    """

    order = models.ForeignKey(
        Order,
        on_delete=models.CASCADE,
        related_name='items',
    )
    
    product = models.ForeignKey(
        'products.Product',
        on_delete=models.PROTECT,
        related_name='order_items',
    )
    
    quantity = models.PositiveIntegerField(
        _('quantity'),
        default=1,
        validators=[MinValueValidator(1)],
    )
    
    unit_price = models.DecimalField(
        _('unit price'),
        max_digits=10,
        decimal_places=2,
        help_text=_('Price at time of order'),
    )
    
    total = models.DecimalField(
        _('total'),
        max_digits=10,
        decimal_places=2,
    )
    
    # Modifiers (e.g., "no ice", "extra lime")
    modifiers = models.TextField(
        _('modifiers'),
        blank=True,
        help_text=_('Special instructions or modifiers'),
    )
    
    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)
    updated_at = models.DateTimeField(_('updated at'), auto_now=True)

    class Meta:
        verbose_name = _('order item')
        verbose_name_plural = _('order items')
        ordering = ['id']

    def __str__(self):
        return f"{self.product.name} x {self.quantity}"

    def save(self, *args, **kwargs):
        if not self.unit_price:
            self.unit_price = self.product.price
        
        self.total = self.unit_price * self.quantity
        super().save(*args, **kwargs)
        
        # Update order subtotal
        self.order.calculate_subtotal()
        self.order.save()
