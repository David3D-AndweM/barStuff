"""
WebSocket consumers for real-time updates.
"""

import json
from channels.generic.websocket import AsyncWebsocketConsumer
from channels.db import database_sync_to_async
from django.contrib.auth import get_user_model

User = get_user_model()


class DashboardConsumer(AsyncWebsocketConsumer):
    """
    WebSocket consumer for real-time dashboard updates.
    Broadcasts order updates, inventory alerts, and sales data.
    """

    async def connect(self):
        """Handle WebSocket connection."""
        self.user = self.scope["user"]

        # Reject anonymous users
        if self.user.is_anonymous:
            await self.close()
            return

        # Get store/bar from query params
        self.store_id = self.scope['url_route']['kwargs'].get('store_id')
        self.bar_till_id = self.scope['url_route']['kwargs'].get('bar_till_id')

        # Verify user has access to this store/bar
        has_access = await self.check_user_access()
        if not has_access:
            await self.close()
            return

        # Create group name based on store or bar
        if self.bar_till_id:
            self.group_name = f'bar_{self.bar_till_id}'
        elif self.store_id:
            self.group_name = f'store_{self.store_id}'
        else:
            self.group_name = 'global'

        # Join group
        await self.channel_layer.group_add(
            self.group_name,
            self.channel_name
        )

        await self.accept()

        # Send connection success message
        await self.send(text_data=json.dumps({
            'type': 'connection_established',
            'message': f'Connected to {self.group_name}'
        }))

    async def disconnect(self, close_code):
        """Handle WebSocket disconnection."""
        # Leave group
        if hasattr(self, 'group_name'):
            await self.channel_layer.group_discard(
                self.group_name,
                self.channel_name
            )

    async def receive(self, text_data):
        """Handle messages from WebSocket."""
        data = json.loads(text_data)
        message_type = data.get('type')

        # Echo back received message (for testing)
        await self.send(text_data=json.dumps({
            'type': 'echo',
            'data': data
        }))

    # Broadcast message types
    async def order_created(self, event):
        """Broadcast new order creation."""
        await self.send(text_data=json.dumps({
            'type': 'order_created',
            'order': event['order']
        }))

    async def order_updated(self, event):
        """Broadcast order update."""
        await self.send(text_data=json.dumps({
            'type': 'order_updated',
            'order': event['order']
        }))

    async def inventory_alert(self, event):
        """Broadcast inventory low stock alert."""
        await self.send(text_data=json.dumps({
            'type': 'inventory_alert',
            'alert': event['alert']
        }))

    async def cash_up_completed(self, event):
        """Broadcast cash-up completion."""
        await self.send(text_data=json.dumps({
            'type': 'cash_up_completed',
            'cash_up': event['cash_up']
        }))

    async def suspicious_activity(self, event):
        """Broadcast suspicious activity alert."""
        await self.send(text_data=json.dumps({
            'type': 'suspicious_activity',
            'activity': event['activity']
        }))

    async def sync_status(self, event):
        """Broadcast sync status update."""
        await self.send(text_data=json.dumps({
            'type': 'sync_status',
            'status': event['status']
        }))

    async def sales_update(self, event):
        """Broadcast sales statistics update."""
        await self.send(text_data=json.dumps({
            'type': 'sales_update',
            'stats': event['stats']
        }))

    @database_sync_to_async
    def check_user_access(self):
        """Check if user has access to the requested store/bar."""
        if self.user.role == 'OWNER':
            return True

        if self.bar_till_id:
            return self.user.assigned_bars.filter(id=self.bar_till_id).exists()

        if self.store_id:
            return self.user.assigned_stores.filter(id=self.store_id).exists()

        return False


class NotificationConsumer(AsyncWebsocketConsumer):
    """
    WebSocket consumer for user-specific notifications.
    """

    async def connect(self):
        """Handle WebSocket connection."""
        self.user = self.scope["user"]

        # Reject anonymous users
        if self.user.is_anonymous:
            await self.close()
            return

        # Create user-specific group
        self.group_name = f'user_{self.user.id}'

        # Join group
        await self.channel_layer.group_add(
            self.group_name,
            self.channel_name
        )

        await self.accept()

        # Send connection success message
        await self.send(text_data=json.dumps({
            'type': 'connection_established',
            'message': 'Connected to notifications'
        }))

    async def disconnect(self, close_code):
        """Handle WebSocket disconnection."""
        if hasattr(self, 'group_name'):
            await self.channel_layer.group_discard(
                self.group_name,
                self.channel_name
            )

    async def receive(self, text_data):
        """Handle messages from WebSocket."""
        data = json.loads(text_data)

        # Mark notification as read
        if data.get('type') == 'mark_read':
            notification_id = data.get('notification_id')
            # TODO: Mark notification as read in database
            await self.send(text_data=json.dumps({
                'type': 'notification_read',
                'notification_id': notification_id
            }))

    # Notification types
    async def notification(self, event):
        """Send notification to user."""
        await self.send(text_data=json.dumps({
            'type': 'notification',
            'notification': event['notification']
        }))

    async def stock_request_update(self, event):
        """Notify user about stock request status."""
        await self.send(text_data=json.dumps({
            'type': 'stock_request_update',
            'request': event['request']
        }))

    async def expense_approval(self, event):
        """Notify user about expense approval/rejection."""
        await self.send(text_data=json.dumps({
            'type': 'expense_approval',
            'expense': event['expense']
        }))
