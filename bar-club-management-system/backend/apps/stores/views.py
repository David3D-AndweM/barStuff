"""
Views for stores app.
"""

from rest_framework import viewsets, permissions
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import Store, BarTill
from .serializers import (
    StoreSerializer, StoreListSerializer,
    BarTillSerializer, BarTillListSerializer
)


class StoreViewSet(viewsets.ModelViewSet):
    queryset = Store.objects.all()
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        if self.action == 'list':
            return StoreListSerializer
        return StoreSerializer

    def get_queryset(self):
        user = self.request.user
        if user.role == 'OWNER':
            return Store.objects.all()
        return user.assigned_stores.all()

    @action(detail=True, methods=['get'])
    def bars_tills(self, request, pk=None):
        store = self.get_object()
        bars_tills = BarTill.objects.filter(store=store)
        serializer = BarTillListSerializer(bars_tills, many=True)
        return Response(serializer.data)


class BarTillViewSet(viewsets.ModelViewSet):
    queryset = BarTill.objects.all()
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        if self.action == 'list':
            return BarTillListSerializer
        return BarTillSerializer

    def get_queryset(self):
        user = self.request.user
        if user.role == 'OWNER':
            return BarTill.objects.all()
        return user.assigned_bars.all()
