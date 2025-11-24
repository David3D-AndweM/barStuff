"""
Finance models for the Bar/Club Management System.
"""

from django.db import models
from django.utils.translation import gettext_lazy as _
from django.core.validators import MinValueValidator
from decimal import Decimal


class CashUp(models.Model):
    """
    Daily cash reconciliation for a bar/till.
    """

    bar_till = models.ForeignKey(
        'stores.BarTill',
        on_delete=models.PROTECT,
        related_name='cash_ups',
    )
    
    # Expected amounts (from system)
    expected_cash = models.DecimalField(
        _('expected cash'),
        max_digits=10,
        decimal_places=2,
        default=Decimal('0.00'),
        help_text=_('Cash sales recorded in system'),
    )
    expected_mobile_money = models.DecimalField(
        _('expected mobile money'),
        max_digits=10,
        decimal_places=2,
        default=Decimal('0.00'),
    )
    expected_card = models.DecimalField(
        _('expected card'),
        max_digits=10,
        decimal_places=2,
        default=Decimal('0.00'),
    )
    
    # Actual amounts (counted/verified)
    actual_cash = models.DecimalField(
        _('actual cash'),
        max_digits=10,
        decimal_places=2,
        validators=[MinValueValidator(Decimal('0.00'))],
    )
    actual_mobile_money = models.DecimalField(
        _('actual mobile money'),
        max_digits=10,
        decimal_places=2,
        default=Decimal('0.00'),
        validators=[MinValueValidator(Decimal('0.00'))],
    )
    actual_card = models.DecimalField(
        _('actual card'),
        max_digits=10,
        decimal_places=2,
        default=Decimal('0.00'),
        validators=[MinValueValidator(Decimal('0.00'))],
    )
    
    # Variances
    cash_variance = models.DecimalField(
        _('cash variance'),
        max_digits=10,
        decimal_places=2,
        default=Decimal('0.00'),
        help_text=_('Actual - Expected'),
    )
    
    variance_reason = models.TextField(
        _('variance reason'),
        blank=True,
        help_text=_('Explanation for significant variance'),
    )
    
    # Performed by
    performed_by = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        related_name='cash_ups_performed',
        null=True,
        limit_choices_to={'role__in': ['MANAGER', 'OWNER']},
    )
    
    # Date range
    date = models.DateField(_('date'))
    shift_start = models.DateTimeField(_('shift start'), null=True, blank=True)
    shift_end = models.DateTimeField(_('shift end'), null=True, blank=True)
    
    notes = models.TextField(_('notes'), blank=True)
    
    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)
    updated_at = models.DateTimeField(_('updated at'), auto_now=True)

    class Meta:
        verbose_name = _('cash-up')
        verbose_name_plural = _('cash-ups')
        ordering = ['-date', '-created_at']
        unique_together = [['bar_till', 'date']]
        indexes = [
            models.Index(fields=['bar_till', '-date']),
            models.Index(fields=['-date']),
        ]

    def __str__(self):
        return f"Cash-up: {self.bar_till} - {self.date}"

    def save(self, *args, **kwargs):
        # Calculate variance
        self.cash_variance = self.actual_cash - self.expected_cash
        super().save(*args, **kwargs)

    @property
    def expected_total(self):
        """Total expected across all payment methods."""
        return self.expected_cash + self.expected_mobile_money + self.expected_card

    @property
    def actual_total(self):
        """Total actual across all payment methods."""
        return self.actual_cash + self.actual_mobile_money + self.actual_card

    @property
    def total_variance(self):
        """Total variance across all payment methods."""
        return self.actual_total - self.expected_total

    @property
    def variance_percentage(self):
        """Variance as percentage of expected."""
        if self.expected_total > 0:
            return (self.total_variance / self.expected_total) * 100
        return 0


class Expense(models.Model):
    """
    Records business expenses.
    """

    class Category(models.TextChoices):
        UTILITIES = 'UTILITIES', _('Utilities')
        SUPPLIES = 'SUPPLIES', _('Supplies')
        WAGES = 'WAGES', _('Wages')
        RENT = 'RENT', _('Rent')
        MAINTENANCE = 'MAINTENANCE', _('Maintenance')
        MARKETING = 'MARKETING', _('Marketing')
        TRANSPORT = 'TRANSPORT', _('Transport')
        OTHER = 'OTHER', _('Other')

    store = models.ForeignKey(
        'stores.Store',
        on_delete=models.CASCADE,
        related_name='expenses',
    )
    
    category = models.CharField(
        _('category'),
        max_length=15,
        choices=Category.choices,
    )
    
    amount = models.DecimalField(
        _('amount'),
        max_digits=10,
        decimal_places=2,
        validators=[MinValueValidator(Decimal('0.01'))],
    )
    
    description = models.CharField(
        _('description'),
        max_length=200,
    )
    
    notes = models.TextField(
        _('notes'),
        blank=True,
    )
    
    # Receipt
    receipt_image = models.ImageField(
        _('receipt image'),
        upload_to='receipts/',
        blank=True,
        null=True,
    )
    
    receipt_number = models.CharField(
        _('receipt number'),
        max_length=100,
        blank=True,
    )
    
    # Recorded by
    recorded_by = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        related_name='expenses_recorded',
        null=True,
    )
    
    # Approved by (for large expenses)
    approved_by = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        related_name='expenses_approved',
        null=True,
        blank=True,
        limit_choices_to={'role__in': ['OWNER', 'MANAGER']},
    )
    
    is_approved = models.BooleanField(
        _('approved'),
        default=False,
    )
    
    # Date
    expense_date = models.DateField(_('expense date'))
    
    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)
    updated_at = models.DateTimeField(_('updated at'), auto_now=True)

    class Meta:
        verbose_name = _('expense')
        verbose_name_plural = _('expenses')
        ordering = ['-expense_date', '-created_at']
        indexes = [
            models.Index(fields=['store', '-expense_date']),
            models.Index(fields=['category']),
            models.Index(fields=['-expense_date']),
        ]

    def __str__(self):
        return f"{self.category}: ${self.amount} - {self.description}"


class Receipt(models.Model):
    """
    Digital receipt storage for orders.
    """

    order = models.OneToOneField(
        'orders.Order',
        on_delete=models.CASCADE,
        related_name='receipt',
    )
    
    receipt_number = models.CharField(
        _('receipt number'),
        max_length=50,
        unique=True,
    )
    
    # Receipt content (for reprinting)
    content = models.TextField(
        _('receipt content'),
        help_text=_('Formatted receipt text'),
    )
    
    # PDF version (optional)
    pdf_file = models.FileField(
        _('PDF file'),
        upload_to='receipts/pdf/',
        blank=True,
        null=True,
    )
    
    printed_count = models.PositiveIntegerField(
        _('printed count'),
        default=0,
        help_text=_('Number of times this receipt was printed'),
    )
    
    last_printed_at = models.DateTimeField(
        _('last printed at'),
        null=True,
        blank=True,
    )
    
    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)

    class Meta:
        verbose_name = _('receipt')
        verbose_name_plural = _('receipts')
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['receipt_number']),
            models.Index(fields=['-created_at']),
        ]

    def __str__(self):
        return f"Receipt {self.receipt_number}"
