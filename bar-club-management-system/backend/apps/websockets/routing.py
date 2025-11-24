"""
WebSocket URL routing.
"""

from django.urls import re_path
from . import consumers

websocket_urlpatterns = [
    # Dashboard WebSocket - store level
    re_path(r'ws/dashboard/store/(?P<store_id>\d+)/$', consumers.DashboardConsumer.as_asgi()),

    # Dashboard WebSocket - bar/till level
    re_path(r'ws/dashboard/bar/(?P<bar_till_id>\d+)/$', consumers.DashboardConsumer.as_asgi()),

    # Dashboard WebSocket - global (for owners)
    re_path(r'ws/dashboard/$', consumers.DashboardConsumer.as_asgi()),

    # User notifications
    re_path(r'ws/notifications/$', consumers.NotificationConsumer.as_asgi()),
]
