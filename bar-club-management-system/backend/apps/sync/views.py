"""
Views for sync app.
"""

from rest_framework import viewsets, permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import SyncQueue, SyncLog
from .serializers import SyncQueueSerializer, SyncQueueListSerializer, SyncLogSerializer, SyncLogListSerializer


class SyncQueueViewSet(viewsets.ModelViewSet):
    queryset = SyncQueue.objects.all()
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        if self.action == 'list':
            return SyncQueueListSerializer
        return SyncQueueSerializer

    @action(detail=True, methods=['post'])
    def retry(self, request, pk=None):
        sync_item = self.get_object()
        if sync_item.status not in ['FAILED', 'CONFLICT']:
            return Response({'error': 'Only failed or conflicted items can be retried'}, status=status.HTTP_400_BAD_REQUEST)
        sync_item.status = 'PENDING'
        sync_item.error_message = ''
        sync_item.save()
        return Response({'status': 'Item queued for retry'})

    @action(detail=True, methods=['post'])
    def resolve_conflict(self, request, pk=None):
        sync_item = self.get_object()
        if sync_item.status != 'CONFLICT':
            return Response({'error': 'Only conflicted items can be resolved'}, status=status.HTTP_400_BAD_REQUEST)
        resolution_strategy = request.data.get('resolution_strategy')
        if not resolution_strategy:
            return Response({'error': 'Resolution strategy required'}, status=status.HTTP_400_BAD_REQUEST)
        sync_item.status = 'PENDING'
        sync_item.resolution_strategy = resolution_strategy
        sync_item.resolved_by = request.user
        sync_item.save()
        return Response({'status': 'Conflict resolved, queued for sync'})


class SyncLogViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = SyncLog.objects.all()
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        if self.action == 'list':
            return SyncLogListSerializer
        return SyncLogSerializer
