"""
Sync models for handling offline data synchronization.
"""

from django.db import models
from django.utils.translation import gettext_lazy as _


class SyncQueue(models.Model):
    """
    Queue for tracking data that needs to be synchronized.
    Used when POS operates offline and syncs later.
    """

    class EntityType(models.TextChoices):
        ORDER = 'ORDER', _('Order')
        STOCK_MOVEMENT = 'STOCK_MOVEMENT', _('Stock Movement')
        CASH_UP = 'CASH_UP', _('Cash Up')
        INVENTORY_ADJUSTMENT = 'INVENTORY_ADJUSTMENT', _('Inventory Adjustment')

    class Status(models.TextChoices):
        PENDING = 'PENDING', _('Pending')
        PROCESSING = 'PROCESSING', _('Processing')
        COMPLETED = 'COMPLETED', _('Completed')
        FAILED = 'FAILED', _('Failed')
        CONFLICT = 'CONFLICT', _('Conflict')

    # Device/Client information
    device_id = models.CharField(
        _('device ID'),
        max_length=100,
        help_text=_('Unique identifier for the device'),
    )
    
    bar_till = models.ForeignKey(
        'stores.BarTill',
        on_delete=models.CASCADE,
        related_name='sync_queue',
    )
    
    # Entity information
    entity_type = models.CharField(
        _('entity type'),
        max_length=25,
        choices=EntityType.choices,
    )
    
    entity_id = models.CharField(
        _('entity ID'),
        max_length=100,
        help_text=_('ID from offline system'),
    )
    
    # Data payload
    data = models.JSONField(
        _('data'),
        help_text=_('Complete data for the entity'),
    )
    
    # Sync status
    status = models.CharField(
        _('status'),
        max_length=15,
        choices=Status.choices,
        default=Status.PENDING,
    )
    
    # Processing details
    attempts = models.PositiveIntegerField(
        _('sync attempts'),
        default=0,
    )
    
    error_message = models.TextField(
        _('error message'),
        blank=True,
    )
    
    conflict_details = models.JSONField(
        _('conflict details'),
        null=True,
        blank=True,
        help_text=_('Details of any conflicts found during sync'),
    )
    
    # Resolution (if conflict)
    resolved_by = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        related_name='sync_conflicts_resolved',
        null=True,
        blank=True,
    )
    
    resolution_strategy = models.CharField(
        _('resolution strategy'),
        max_length=50,
        blank=True,
        help_text=_('How the conflict was resolved (e.g., "last-write-wins", "manual")'),
    )
    
    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)
    processed_at = models.DateTimeField(_('processed at'), null=True, blank=True)
    completed_at = models.DateTimeField(_('completed at'), null=True, blank=True)

    class Meta:
        verbose_name = _('sync queue item')
        verbose_name_plural = _('sync queue')
        ordering = ['created_at']
        indexes = [
            models.Index(fields=['status', 'created_at']),
            models.Index(fields=['device_id', 'status']),
            models.Index(fields=['bar_till', 'status']),
            models.Index(fields=['entity_type', 'entity_id']),
        ]

    def __str__(self):
        return f"{self.entity_type} - {self.entity_id} - {self.status}"


class SyncLog(models.Model):
    """
    Log of all sync operations for debugging and monitoring.
    """

    device_id = models.CharField(
        _('device ID'),
        max_length=100,
    )
    
    bar_till = models.ForeignKey(
        'stores.BarTill',
        on_delete=models.CASCADE,
        related_name='sync_logs',
    )
    
    # Sync session
    session_id = models.CharField(
        _('session ID'),
        max_length=100,
        help_text=_('Groups related sync operations'),
    )
    
    # Statistics
    items_sent = models.PositiveIntegerField(
        _('items sent'),
        default=0,
    )
    
    items_successful = models.PositiveIntegerField(
        _('items successful'),
        default=0,
    )
    
    items_failed = models.PositiveIntegerField(
        _('items failed'),
        default=0,
    )
    
    items_conflicted = models.PositiveIntegerField(
        _('items conflicted'),
        default=0,
    )
    
    # Duration
    duration_seconds = models.DecimalField(
        _('duration (seconds)'),
        max_digits=10,
        decimal_places=2,
        null=True,
        blank=True,
    )
    
    # Details
    summary = models.TextField(
        _('summary'),
        blank=True,
    )
    
    errors = models.JSONField(
        _('errors'),
        null=True,
        blank=True,
        help_text=_('List of errors encountered'),
    )
    
    # Timestamps
    started_at = models.DateTimeField(_('started at'), auto_now_add=True)
    completed_at = models.DateTimeField(_('completed at'), null=True, blank=True)

    class Meta:
        verbose_name = _('sync log')
        verbose_name_plural = _('sync logs')
        ordering = ['-started_at']
        indexes = [
            models.Index(fields=['device_id', '-started_at']),
            models.Index(fields=['bar_till', '-started_at']),
            models.Index(fields=['-started_at']),
        ]

    def __str__(self):
        return f"Sync {self.session_id} - {self.started_at}"
