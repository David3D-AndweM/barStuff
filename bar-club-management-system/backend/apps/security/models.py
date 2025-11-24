"""
Security and audit models for the Bar/Club Management System.
"""

from django.db import models
from django.utils.translation import gettext_lazy as _
from django.contrib.contenttypes.fields import GenericForeignKey
from django.contrib.contenttypes.models import ContentType


class AuditLog(models.Model):
    """
    Immutable audit log for all critical operations.
    Tracks all changes for compliance and security.
    """

    class Action(models.TextChoices):
        CREATE = 'CREATE', _('Create')
        UPDATE = 'UPDATE', _('Update')
        DELETE = 'DELETE', _('Delete')
        LOGIN = 'LOGIN', _('Login')
        LOGOUT = 'LOGOUT', _('Logout')
        VOID_ORDER = 'VOID_ORDER', _('Void Order')
        APPLY_DISCOUNT = 'APPLY_DISCOUNT', _('Apply Discount')
        CASH_UP = 'CASH_UP', _('Cash Up')
        STOCK_ISSUE = 'STOCK_ISSUE', _('Stock Issue')
        STOCK_ADJUST = 'STOCK_ADJUST', _('Stock Adjustment')
        PRICE_CHANGE = 'PRICE_CHANGE', _('Price Change')

    # User who performed the action
    user = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        related_name='audit_logs',
        null=True,
        blank=True,
    )
    
    user_username = models.CharField(
        _('username'),
        max_length=150,
        help_text=_('Stored for record keeping even if user is deleted'),
    )
    
    user_role = models.CharField(
        _('user role'),
        max_length=10,
    )
    
    # Action details
    action = models.CharField(
        _('action'),
        max_length=20,
        choices=Action.choices,
    )
    
    description = models.TextField(
        _('description'),
        help_text=_('Human-readable description of the action'),
    )
    
    # Related object (using generic foreign key)
    content_type = models.ForeignKey(
        ContentType,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
    )
    object_id = models.PositiveIntegerField(
        null=True,
        blank=True,
    )
    content_object = GenericForeignKey('content_type', 'object_id')
    
    # Data snapshot (before and after for updates)
    old_values = models.JSONField(
        _('old values'),
        null=True,
        blank=True,
        help_text=_('Values before change'),
    )
    
    new_values = models.JSONField(
        _('new values'),
        null=True,
        blank=True,
        help_text=_('Values after change'),
    )
    
    # Request metadata
    ip_address = models.GenericIPAddressField(
        _('IP address'),
        null=True,
        blank=True,
    )
    
    user_agent = models.CharField(
        _('user agent'),
        max_length=500,
        blank=True,
    )
    
    # Timestamps (immutable - no auto_now)
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)

    class Meta:
        verbose_name = _('audit log')
        verbose_name_plural = _('audit logs')
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['user', '-created_at']),
            models.Index(fields=['action', '-created_at']),
            models.Index(fields=['-created_at']),
            models.Index(fields=['content_type', 'object_id']),
        ]
        # Make records immutable after creation

    def __str__(self):
        return f"{self.user_username} - {self.action} - {self.created_at}"

    def save(self, *args, **kwargs):
        # Only allow creation, no updates
        if self.pk:
            raise ValueError(_('Audit logs cannot be modified'))
        super().save(*args, **kwargs)

    def delete(self, *args, **kwargs):
        # Prevent deletion
        raise ValueError(_('Audit logs cannot be deleted'))


class SuspiciousActivity(models.Model):
    """
    Flags and tracks suspicious activities for theft detection.
    """

    class ActivityType(models.TextChoices):
        EXCESSIVE_VOIDS = 'EXCESSIVE_VOIDS', _('Excessive Voids')
        UNUSUAL_DISCOUNT = 'UNUSUAL_DISCOUNT', _('Unusual Discount')
        STOCK_DISCREPANCY = 'STOCK_DISCREPANCY', _('Stock Discrepancy')
        CASH_VARIANCE = 'CASH_VARIANCE', _('Cash Variance')
        UNAUTHORIZED_ACCESS = 'UNAUTHORIZED_ACCESS', _('Unauthorized Access')
        FREE_DRINKS = 'FREE_DRINKS', _('Free Drinks Pattern')
        DRAWER_OPENS = 'DRAWER_OPENS', _('Excessive Drawer Opens')

    class Severity(models.TextChoices):
        LOW = 'LOW', _('Low')
        MEDIUM = 'MEDIUM', _('Medium')
        HIGH = 'HIGH', _('High')
        CRITICAL = 'CRITICAL', _('Critical')

    class Status(models.TextChoices):
        PENDING = 'PENDING', _('Pending Review')
        INVESTIGATING = 'INVESTIGATING', _('Investigating')
        RESOLVED = 'RESOLVED', _('Resolved')
        FALSE_POSITIVE = 'FALSE_POSITIVE', _('False Positive')

    activity_type = models.CharField(
        _('activity type'),
        max_length=25,
        choices=ActivityType.choices,
    )
    
    severity = models.CharField(
        _('severity'),
        max_length=10,
        choices=Severity.choices,
        default=Severity.MEDIUM,
    )
    
    status = models.CharField(
        _('status'),
        max_length=15,
        choices=Status.choices,
        default=Status.PENDING,
    )
    
    # Involved parties
    user = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        related_name='suspicious_activities',
        null=True,
        help_text=_('User whose activity triggered the alert'),
    )
    
    bar_till = models.ForeignKey(
        'stores.BarTill',
        on_delete=models.SET_NULL,
        related_name='suspicious_activities',
        null=True,
        blank=True,
    )
    
    # Details
    description = models.TextField(
        _('description'),
        help_text=_('Description of the suspicious activity'),
    )
    
    evidence = models.JSONField(
        _('evidence'),
        help_text=_('Supporting data/evidence'),
    )
    
    # Investigation
    investigated_by = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        related_name='investigations',
        null=True,
        blank=True,
        limit_choices_to={'role__in': ['OWNER', 'MANAGER']},
    )
    
    investigation_notes = models.TextField(
        _('investigation notes'),
        blank=True,
    )
    
    resolution = models.TextField(
        _('resolution'),
        blank=True,
        help_text=_('How the issue was resolved'),
    )
    
    # Timestamps
    detected_at = models.DateTimeField(_('detected at'), auto_now_add=True)
    reviewed_at = models.DateTimeField(_('reviewed at'), null=True, blank=True)
    resolved_at = models.DateTimeField(_('resolved at'), null=True, blank=True)

    class Meta:
        verbose_name = _('suspicious activity')
        verbose_name_plural = _('suspicious activities')
        ordering = ['-detected_at']
        indexes = [
            models.Index(fields=['status', '-detected_at']),
            models.Index(fields=['severity', '-detected_at']),
            models.Index(fields=['user', '-detected_at']),
            models.Index(fields=['-detected_at']),
        ]

    def __str__(self):
        return f"{self.activity_type} - {self.severity} - {self.status}"
