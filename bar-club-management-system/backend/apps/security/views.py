"""
Views for security app.
"""

from rest_framework import viewsets, permissions
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import AuditLog, SuspiciousActivity
from .serializers import AuditLogSerializer, AuditLogListSerializer, SuspiciousActivitySerializer, SuspiciousActivityListSerializer


class AuditLogViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = AuditLog.objects.all()
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        if self.action == 'list':
            return AuditLogListSerializer
        return AuditLogSerializer

    def get_queryset(self):
        if self.request.user.role not in ['OWNER', 'MANAGER']:
            return AuditLog.objects.none()
        return AuditLog.objects.all()


class SuspiciousActivityViewSet(viewsets.ModelViewSet):
    queryset = SuspiciousActivity.objects.all()
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        if self.action == 'list':
            return SuspiciousActivityListSerializer
        return SuspiciousActivitySerializer

    def get_queryset(self):
        if self.request.user.role not in ['OWNER', 'MANAGER']:
            return SuspiciousActivity.objects.none()
        return SuspiciousActivity.objects.all()

    @action(detail=True, methods=['post'])
    def investigate(self, request, pk=None):
        activity = self.get_object()
        if activity.status != 'PENDING':
            return Response({'error': 'Only pending activities can be investigated'}, status=400)
        activity.status = 'INVESTIGATING'
        activity.investigated_by = request.user
        activity.save()
        return Response({'status': 'Investigation started'})

    @action(detail=True, methods=['post'])
    def resolve(self, request, pk=None):
        activity = self.get_object()
        resolution = request.data.get('resolution')
        if not resolution:
            return Response({'error': 'Resolution required'}, status=400)
        activity.status = 'RESOLVED'
        activity.resolution = resolution
        activity.save()
        return Response({'status': 'Activity resolved'})

    @action(detail=True, methods=['post'])
    def mark_false_positive(self, request, pk=None):
        activity = self.get_object()
        activity.status = 'FALSE_POSITIVE'
        activity.save()
        return Response({'status': 'Marked as false positive'})
