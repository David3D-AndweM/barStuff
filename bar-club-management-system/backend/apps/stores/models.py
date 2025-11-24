"""
Store and Bar/Till models for the Bar/Club Management System.
"""

from django.db import models
from django.utils.translation import gettext_lazy as _
from django.core.validators import RegexValidator


class Store(models.Model):
    """
    Represents a physical store/branch location.

    Each store can have multiple bars/tills and manages its own inventory.
    Owners can have multiple stores.
    """

    name = models.CharField(
        _('store name'),
        max_length=200,
        help_text=_('Name of the store/branch'),
    )
    address = models.TextField(
        _('address'),
        help_text=_('Physical address of the store'),
    )
    phone = models.CharField(
        _('phone number'),
        max_length=20,
        blank=True,
        validators=[
            RegexValidator(
                regex=r'^\+?1?\d{9,15}$',
                message=_('Phone number must be entered in the format: +999999999. Up to 15 digits allowed.'),
            ),
        ],
    )
    email = models.EmailField(
        _('email address'),
        blank=True,
    )

    # Business Details
    tax_id = models.CharField(
        _('tax ID/registration number'),
        max_length=50,
        blank=True,
        help_text=_('Business registration or tax ID number'),
    )

    # Owner
    owner = models.ForeignKey(
        'accounts.User',
        on_delete=models.PROTECT,
        related_name='owned_stores',
        limit_choices_to={'role': 'OWNER'},
        help_text=_('Owner of this store'),
    )

    # Status
    is_active = models.BooleanField(
        _('active'),
        default=True,
        help_text=_('Whether this store is currently operating'),
    )

    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)
    updated_at = models.DateTimeField(_('updated at'), auto_now=True)

    class Meta:
        verbose_name = _('store')
        verbose_name_plural = _('stores')
        ordering = ['name']
        indexes = [
            models.Index(fields=['name']),
            models.Index(fields=['owner']),
            models.Index(fields=['is_active']),
        ]

    def __str__(self):
        return self.name

    def get_total_bars(self):
        """Get total number of bars/tills in this store."""
        return self.bars.count()

    def get_active_bars(self):
        """Get count of active bars/tills."""
        return self.bars.filter(is_active=True).count()


class BarTill(models.Model):
    """
    Represents a Bar or Till (Point of Sale) within a store.

    Each bar/till can:
    - Have assigned staff (waiters, cashiers)
    - Place orders (waiter-assisted or direct customer)
    - Maintain its own inventory
    - Track sales performance
    """

    class Type(models.TextChoices):
        BAR = 'BAR', _('Bar')
        TILL = 'TILL', _('Till/Cashier')
        COUNTER = 'COUNTER', _('Counter')

    # Basic Information
    name = models.CharField(
        _('bar/till name'),
        max_length=100,
        help_text=_('Name of the bar or till'),
    )
    type = models.CharField(
        _('type'),
        max_length=10,
        choices=Type.choices,
        default=Type.BAR,
    )
    location = models.CharField(
        _('location'),
        max_length=200,
        blank=True,
        help_text=_('Location within the store (e.g., "Ground Floor", "VIP Section")'),
    )

    # Store Association
    store = models.ForeignKey(
        Store,
        on_delete=models.CASCADE,
        related_name='bars',
        help_text=_('Store this bar/till belongs to'),
    )

    # Operating Hours
    opens_at = models.TimeField(
        _('opens at'),
        blank=True,
        null=True,
        help_text=_('Time this bar/till opens'),
    )
    closes_at = models.TimeField(
        _('closes at'),
        blank=True,
        null=True,
        help_text=_('Time this bar/till closes'),
    )

    # Status
    is_active = models.BooleanField(
        _('active'),
        default=True,
        help_text=_('Whether this bar/till is currently operational'),
    )

    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)
    updated_at = models.DateTimeField(_('updated at'), auto_now=True)

    class Meta:
        verbose_name = _('bar/till')
        verbose_name_plural = _('bars/tills')
        ordering = ['store', 'name']
        indexes = [
            models.Index(fields=['store', 'name']),
            models.Index(fields=['is_active']),
        ]
        unique_together = [['store', 'name']]

    def __str__(self):
        return f"{self.store.name} - {self.name}"

    def get_assigned_staff_count(self):
        """Get count of staff assigned to this bar/till."""
        return self.staff.count()

    def is_open_now(self):
        """Check if bar/till is currently open based on operating hours."""
        if not self.opens_at or not self.closes_at:
            return True  # No hours restriction

        from django.utils import timezone
        now = timezone.now().time()
        return self.opens_at <= now <= self.closes_at
