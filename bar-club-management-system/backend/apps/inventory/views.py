"""
Views for inventory app.
"""

from rest_framework import viewsets, permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response
from django.db import models
from .models import Inventory, StockMovement, StockRequest
from .serializers import InventorySerializer, InventoryListSerializer, StockMovementSerializer, StockRequestSerializer


class InventoryViewSet(viewsets.ModelViewSet):
    queryset = Inventory.objects.all()
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        if self.action == 'list':
            return InventoryListSerializer
        return InventorySerializer

    def get_queryset(self):
        queryset = Inventory.objects.all()
        location_type = self.request.query_params.get('location_type', None)
        if location_type:
            queryset = queryset.filter(location_type=location_type)
        store_id = self.request.query_params.get('store', None)
        if store_id:
            queryset = queryset.filter(store_id=store_id)
        bar_till_id = self.request.query_params.get('bar_till', None)
        if bar_till_id:
            queryset = queryset.filter(bar_till_id=bar_till_id)
        return queryset.select_related('product', 'store', 'bar_till')

    @action(detail=False, methods=['get'])
    def low_stock(self, request):
        low_stock_items = Inventory.objects.filter(quantity__lte=models.F('minimum_quantity'))
        serializer = InventoryListSerializer(low_stock_items, many=True)
        return Response(serializer.data)


class StockMovementViewSet(viewsets.ModelViewSet):
    queryset = StockMovement.objects.all()
    serializer_class = StockMovementSerializer
    permission_classes = [permissions.IsAuthenticated]

    def perform_create(self, serializer):
        serializer.save(performed_by=self.request.user)


class StockRequestViewSet(viewsets.ModelViewSet):
    queryset = StockRequest.objects.all()
    serializer_class = StockRequestSerializer
    permission_classes = [permissions.IsAuthenticated]

    def perform_create(self, serializer):
        serializer.save(requested_by=self.request.user)

    @action(detail=True, methods=['post'])
    def approve(self, request, pk=None):
        stock_request = self.get_object()
        if stock_request.status != 'PENDING':
            return Response({'error': 'Only pending requests can be approved'}, status=status.HTTP_400_BAD_REQUEST)
        quantity_approved = request.data.get('quantity_approved')
        if not quantity_approved:
            return Response({'error': 'Quantity approved required'}, status=status.HTTP_400_BAD_REQUEST)
        stock_request.status = 'APPROVED'
        stock_request.quantity_approved = quantity_approved
        stock_request.reviewed_by = request.user
        stock_request.save()
        return Response({'status': 'Request approved'})

    @action(detail=True, methods=['post'])
    def reject(self, request, pk=None):
        stock_request = self.get_object()
        rejection_reason = request.data.get('rejection_reason')
        if not rejection_reason:
            return Response({'error': 'Rejection reason required'}, status=status.HTTP_400_BAD_REQUEST)
        stock_request.status = 'REJECTED'
        stock_request.rejection_reason = rejection_reason
        stock_request.reviewed_by = request.user
        stock_request.save()
        return Response({'status': 'Request rejected'})

    @action(detail=True, methods=['post'])
    def fulfill(self, request, pk=None):
        stock_request = self.get_object()
        if stock_request.status != 'APPROVED':
            return Response({'error': 'Only approved requests can be fulfilled'}, status=status.HTTP_400_BAD_REQUEST)
        stock_request.status = 'FULFILLED'
        stock_request.save()
        return Response({'status': 'Request fulfilled'})
