"""
Celery tasks for offline sync processing.
"""

from celery import shared_task
from django.utils import timezone
from .models import SyncQueue, SyncLog
from apps.orders.models import Order, OrderItem
from apps.inventory.models import StockMovement
from apps.finance.models import CashUp
from apps.websockets.utils import broadcast_sync_status
import uuid


@shared_task
def process_sync_queue():
    """
    Process pending sync queue items.
    Runs every 5 minutes via Celery Beat.
    """
    pending_items = SyncQueue.objects.filter(
        status='PENDING'
    ).order_by('created_at')[:100]  # Process 100 items at a time

    processed = 0
    failed = 0
    conflicted = 0

    for item in pending_items:
        try:
            # Update status to processing
            item.status = 'PROCESSING'
            item.attempts += 1
            item.processed_at = timezone.now()
            item.save()

            # Process based on entity type
            if item.entity_type == 'ORDER':
                result = process_order_sync(item)
            elif item.entity_type == 'STOCK_MOVEMENT':
                result = process_stock_movement_sync(item)
            elif item.entity_type == 'CASH_UP':
                result = process_cashup_sync(item)
            else:
                result = {'status': 'failed', 'error': 'Unknown entity type'}

            # Update item based on result
            if result['status'] == 'success':
                item.status = 'COMPLETED'
                item.completed_at = timezone.now()
                processed += 1
            elif result['status'] == 'conflict':
                item.status = 'CONFLICT'
                item.conflict_details = result.get('conflict_details', {})
                conflicted += 1
            else:
                item.status = 'FAILED'
                item.error_message = result.get('error', 'Unknown error')
                failed += 1

            item.save()

            # Broadcast status update
            broadcast_sync_status({
                'item_id': item.id,
                'entity_type': item.entity_type,
                'status': item.status
            }, item.bar_till_id)

        except Exception as e:
            item.status = 'FAILED'
            item.error_message = str(e)
            item.save()
            failed += 1

    return f'Processed {processed}, Failed {failed}, Conflicted {conflicted}'


def process_order_sync(sync_item):
    """Process order synchronization."""
    try:
        data = sync_item.data

        # Check for conflicts (order with same number already exists)
        if Order.objects.filter(order_number=data['order_number']).exists():
            return {
                'status': 'conflict',
                'conflict_details': {
                    'reason': 'Order number already exists',
                    'order_number': data['order_number']
                }
            }

        # Create order
        order_items = data.pop('items', [])
        order = Order.objects.create(**data)

        # Create order items
        for item_data in order_items:
            OrderItem.objects.create(order=order, **item_data)

        return {'status': 'success'}

    except Exception as e:
        return {'status': 'failed', 'error': str(e)}


def process_stock_movement_sync(sync_item):
    """Process stock movement synchronization."""
    try:
        data = sync_item.data
        StockMovement.objects.create(**data)
        return {'status': 'success'}

    except Exception as e:
        return {'status': 'failed', 'error': str(e)}


def process_cashup_sync(sync_item):
    """Process cash-up synchronization."""
    try:
        data = sync_item.data

        # Check for conflicts (cash-up for same bar/till on same date)
        existing = CashUp.objects.filter(
            bar_till_id=data['bar_till_id'],
            date=data['date']
        ).exists()

        if existing:
            return {
                'status': 'conflict',
                'conflict_details': {
                    'reason': 'Cash-up already exists for this date',
                    'date': str(data['date'])
                }
            }

        CashUp.objects.create(**data)
        return {'status': 'success'}

    except Exception as e:
        return {'status': 'failed', 'error': str(e)}


@shared_task
def create_sync_log(device_id, bar_till_id, session_id, stats):
    """Create a sync log entry."""
    SyncLog.objects.create(
        device_id=device_id,
        bar_till_id=bar_till_id,
        session_id=session_id,
        items_sent=stats.get('items_sent', 0),
        items_successful=stats.get('items_successful', 0),
        items_failed=stats.get('items_failed', 0),
        items_conflicted=stats.get('items_conflicted', 0),
        duration_seconds=stats.get('duration_seconds'),
        summary=stats.get('summary', ''),
        errors=stats.get('errors'),
        completed_at=timezone.now()
    )
