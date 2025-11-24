"""
Celery tasks for inventory management.
"""

from celery import shared_task
from django.db.models import F
from .models import Inventory
from apps.websockets.utils import broadcast_inventory_alert


@shared_task
def check_low_stock():
    """
    Check for low stock items and send alerts.
    Runs hourly via Celery Beat.
    """
    low_stock_items = Inventory.objects.filter(
        quantity__lte=F('minimum_quantity')
    ).select_related('product', 'store', 'bar_till')

    alerts_sent = 0
    for item in low_stock_items:
        alert_data = {
            'product_id': item.product.id,
            'product_name': item.product.name,
            'current_quantity': item.quantity,
            'minimum_quantity': item.minimum_quantity,
            'location_type': item.location_type,
            'location_id': item.store_id if item.store else item.bar_till_id,
            'location_name': item.store.name if item.store else item.bar_till.name
        }

        # Broadcast alert via WebSocket
        store_id = item.store_id if item.store else (item.bar_till.store_id if item.bar_till else None)
        if store_id:
            broadcast_inventory_alert(alert_data, store_id)
            alerts_sent += 1

    return f'Checked inventory. Sent {alerts_sent} low stock alerts.'


@shared_task
def update_inventory_quantity(inventory_id, quantity_change, reason=''):
    """
    Update inventory quantity asynchronously.
    Used for batch operations.
    """
    try:
        inventory = Inventory.objects.get(id=inventory_id)
        inventory.quantity += quantity_change
        inventory.save()
        return f'Updated inventory {inventory_id}: {quantity_change}'
    except Inventory.DoesNotExist:
        return f'Inventory {inventory_id} not found'
