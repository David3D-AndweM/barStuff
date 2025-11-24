"""
Utility functions for sending WebSocket messages.
"""

from channels.layers import get_channel_layer
from asgiref.sync import async_to_sync


def broadcast_order_created(order_data, store_id=None, bar_till_id=None):
    """Broadcast new order creation to dashboard."""
    channel_layer = get_channel_layer()

    groups = []
    if bar_till_id:
        groups.append(f'bar_{bar_till_id}')
    if store_id:
        groups.append(f'store_{store_id}')
    groups.append('global')

    for group in groups:
        async_to_sync(channel_layer.group_send)(
            group,
            {
                'type': 'order_created',
                'order': order_data
            }
        )


def broadcast_order_updated(order_data, store_id=None, bar_till_id=None):
    """Broadcast order update to dashboard."""
    channel_layer = get_channel_layer()

    groups = []
    if bar_till_id:
        groups.append(f'bar_{bar_till_id}')
    if store_id:
        groups.append(f'store_{store_id}')
    groups.append('global')

    for group in groups:
        async_to_sync(channel_layer.group_send)(
            group,
            {
                'type': 'order_updated',
                'order': order_data
            }
        )


def broadcast_inventory_alert(alert_data, store_id):
    """Broadcast low stock alert."""
    channel_layer = get_channel_layer()

    groups = [f'store_{store_id}', 'global']

    for group in groups:
        async_to_sync(channel_layer.group_send)(
            group,
            {
                'type': 'inventory_alert',
                'alert': alert_data
            }
        )


def broadcast_suspicious_activity(activity_data, store_id=None, bar_till_id=None):
    """Broadcast suspicious activity alert."""
    channel_layer = get_channel_layer()

    groups = []
    if bar_till_id:
        groups.append(f'bar_{bar_till_id}')
    if store_id:
        groups.append(f'store_{store_id}')
    groups.append('global')

    for group in groups:
        async_to_sync(channel_layer.group_send)(
            group,
            {
                'type': 'suspicious_activity',
                'activity': activity_data
            }
        )


def send_user_notification(user_id, notification_data):
    """Send notification to specific user."""
    channel_layer = get_channel_layer()

    async_to_sync(channel_layer.group_send)(
        f'user_{user_id}',
        {
            'type': 'notification',
            'notification': notification_data
        }
    )


def broadcast_sync_status(status_data, bar_till_id):
    """Broadcast sync status update."""
    channel_layer = get_channel_layer()

    async_to_sync(channel_layer.group_send)(
        f'bar_{bar_till_id}',
        {
            'type': 'sync_status',
            'status': status_data
        }
    )


def broadcast_sales_update(stats_data, store_id=None, bar_till_id=None):
    """Broadcast sales statistics update."""
    channel_layer = get_channel_layer()

    groups = []
    if bar_till_id:
        groups.append(f'bar_{bar_till_id}')
    if store_id:
        groups.append(f'store_{store_id}')
    groups.append('global')

    for group in groups:
        async_to_sync(channel_layer.group_send)(
            group,
            {
                'type': 'sales_update',
                'stats': stats_data
            }
        )
