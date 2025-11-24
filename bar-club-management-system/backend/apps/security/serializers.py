"""
Serializers for security app.
"""

from rest_framework import serializers
from .models import AuditLog, SuspiciousActivity


class AuditLogSerializer(serializers.ModelSerializer):
    """Serializer for AuditLog model."""

    class Meta:
        model = AuditLog
        fields = [
            'id', 'user', 'user_username', 'user_role', 'action',
            'description', 'content_type', 'object_id',
            'old_values', 'new_values', 'ip_address', 'user_agent',
            'created_at'
        ]
        read_only_fields = fields


class AuditLogListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for audit log lists."""

    class Meta:
        model = AuditLog
        fields = ['id', 'user_username', 'action', 'description', 'created_at']
        read_only_fields = fields


class SuspiciousActivitySerializer(serializers.ModelSerializer):
    """Serializer for SuspiciousActivity model."""

    user_username = serializers.CharField(source='user.username', read_only=True, allow_null=True)
    bar_till_name = serializers.CharField(source='bar_till.name', read_only=True, allow_null=True)
    investigated_by_username = serializers.CharField(source='investigated_by.username', read_only=True, allow_null=True)

    class Meta:
        model = SuspiciousActivity
        fields = [
            'id', 'activity_type', 'severity', 'status', 'user',
            'user_username', 'bar_till', 'bar_till_name', 'description',
            'evidence', 'investigated_by', 'investigated_by_username',
            'investigation_notes', 'resolution', 'detected_at',
            'reviewed_at', 'resolved_at'
        ]
        read_only_fields = ['id', 'detected_at', 'reviewed_at', 'resolved_at']


class SuspiciousActivityListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for suspicious activity lists."""

    user_username = serializers.CharField(source='user.username', read_only=True, allow_null=True)

    class Meta:
        model = SuspiciousActivity
        fields = [
            'id', 'activity_type', 'severity', 'status',
            'user_username', 'detected_at'
        ]
        read_only_fields = fields
