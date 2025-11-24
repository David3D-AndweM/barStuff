"""
Serializers for sync app.
"""

from rest_framework import serializers
from .models import SyncQueue, SyncLog


class SyncQueueSerializer(serializers.ModelSerializer):
    """Serializer for SyncQueue model."""

    bar_till_name = serializers.CharField(source='bar_till.name', read_only=True)
    resolved_by_username = serializers.CharField(source='resolved_by.username', read_only=True, allow_null=True)

    class Meta:
        model = SyncQueue
        fields = [
            'id', 'device_id', 'bar_till', 'bar_till_name',
            'entity_type', 'entity_id', 'data', 'status',
            'attempts', 'error_message', 'conflict_details',
            'resolved_by', 'resolved_by_username', 'resolution_strategy',
            'created_at', 'processed_at', 'completed_at'
        ]
        read_only_fields = ['id', 'created_at', 'processed_at', 'completed_at']


class SyncQueueListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for sync queue lists."""

    bar_till_name = serializers.CharField(source='bar_till.name', read_only=True)

    class Meta:
        model = SyncQueue
        fields = [
            'id', 'entity_type', 'entity_id', 'status',
            'bar_till_name', 'attempts', 'created_at'
        ]
        read_only_fields = fields


class SyncLogSerializer(serializers.ModelSerializer):
    """Serializer for SyncLog model."""

    bar_till_name = serializers.CharField(source='bar_till.name', read_only=True)

    class Meta:
        model = SyncLog
        fields = [
            'id', 'device_id', 'bar_till', 'bar_till_name',
            'session_id', 'items_sent', 'items_successful',
            'items_failed', 'items_conflicted', 'duration_seconds',
            'summary', 'errors', 'started_at', 'completed_at'
        ]
        read_only_fields = ['id', 'started_at', 'completed_at']


class SyncLogListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for sync log lists."""

    bar_till_name = serializers.CharField(source='bar_till.name', read_only=True)

    class Meta:
        model = SyncLog
        fields = [
            'id', 'session_id', 'bar_till_name', 'items_sent',
            'items_successful', 'items_failed', 'started_at'
        ]
        read_only_fields = fields
