"""
Celery tasks for security and audit management.
"""

from celery import shared_task
from django.utils import timezone
from datetime import timedelta
from django.db.models import Count, Q
from .models import AuditLog, SuspiciousActivity
from apps.orders.models import Order
from apps.finance.models import CashUp
from apps.websockets.utils import broadcast_suspicious_activity
from decimal import Decimal


@shared_task
def check_suspicious_activities():
    """
    Analyze system activity and flag suspicious patterns.
    Runs every 30 minutes via Celery Beat.
    """
    now = timezone.now()
    lookback_period = now - timedelta(hours=1)
    flags_created = 0

    # Check for excessive voids by user
    void_threshold = 5
    users_with_voids = Order.objects.filter(
        status='VOIDED',
        voided_at__gte=lookback_period
    ).values('voided_by').annotate(void_count=Count('id')).filter(void_count__gte=void_threshold)

    for user_data in users_with_voids:
        user_id = user_data['voided_by']
        void_count = user_data['void_count']

        # Check if alert already exists
        existing = SuspiciousActivity.objects.filter(
            user_id=user_id,
            activity_type='EXCESSIVE_VOIDS',
            detected_at__gte=lookback_period
        ).exists()

        if not existing:
            activity = SuspiciousActivity.objects.create(
                activity_type='EXCESSIVE_VOIDS',
                severity='HIGH',
                user_id=user_id,
                description=f'User voided {void_count} orders in the last hour',
                evidence={'void_count': void_count, 'period': 'last_hour'}
            )
            flags_created += 1

            # Broadcast alert
            broadcast_suspicious_activity({
                'id': activity.id,
                'type': activity.activity_type,
                'severity': activity.severity,
                'description': activity.description
            })

    # Check for unusual discounts
    discount_threshold = Decimal('50000')  # 50,000 UGX
    large_discounts = Order.objects.filter(
        discount__gte=discount_threshold,
        created_at__gte=lookback_period
    ).select_related('waiter')

    for order in large_discounts:
        existing = SuspiciousActivity.objects.filter(
            user=order.waiter,
            activity_type='UNUSUAL_DISCOUNT',
            detected_at__gte=lookback_period,
            evidence__order_id=order.id
        ).exists()

        if not existing and order.waiter:
            activity = SuspiciousActivity.objects.create(
                activity_type='UNUSUAL_DISCOUNT',
                severity='MEDIUM',
                user=order.waiter,
                description=f'Large discount of {order.discount} on order {order.order_number}',
                evidence={'order_id': order.id, 'discount': str(order.discount)}
            )
            flags_created += 1

    # Check for cash variance in cash-ups
    variance_threshold = Decimal('20000')  # 20,000 UGX
    large_variances = CashUp.objects.filter(
        date__gte=(now - timedelta(days=1)).date(),
        cash_variance__gte=variance_threshold
    ).select_related('performed_by', 'bar_till')

    for cashup in large_variances:
        existing = SuspiciousActivity.objects.filter(
            user=cashup.performed_by,
            activity_type='CASH_VARIANCE',
            detected_at__gte=lookback_period,
            evidence__cashup_id=cashup.id
        ).exists()

        if not existing:
            activity = SuspiciousActivity.objects.create(
                activity_type='CASH_VARIANCE',
                severity='HIGH',
                user=cashup.performed_by,
                bar_till=cashup.bar_till,
                description=f'Cash variance of {cashup.cash_variance} at {cashup.bar_till.name}',
                evidence={'cashup_id': cashup.id, 'variance': str(cashup.cash_variance)}
            )
            flags_created += 1

            # Broadcast alert
            broadcast_suspicious_activity({
                'id': activity.id,
                'type': activity.activity_type,
                'severity': activity.severity,
                'description': activity.description
            }, bar_till_id=cashup.bar_till_id)

    return f'Checked for suspicious activities. Created {flags_created} new flags.'


@shared_task
def cleanup_old_audit_logs():
    """
    Archive or summarize old audit logs.
    Runs monthly via Celery Beat.
    Keep last 12 months of detailed logs.
    """
    cutoff_date = timezone.now() - timedelta(days=365)

    # Count old logs
    old_logs_count = AuditLog.objects.filter(created_at__lt=cutoff_date).count()

    # In production, you might want to:
    # 1. Export to long-term storage (S3, etc)
    # 2. Create summary records
    # 3. Then delete

    # For now, just return count (don't delete since audit logs should be immutable)
    return f'Found {old_logs_count} audit logs older than 12 months. Consider archiving.'
