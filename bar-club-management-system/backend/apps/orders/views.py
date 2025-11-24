"""
Views for orders app.
"""

from rest_framework import viewsets, permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response
from django.utils import timezone
from .models import Order, OrderItem
from .serializers import OrderSerializer, OrderCreateSerializer, OrderListSerializer, OrderItemSerializer


class OrderViewSet(viewsets.ModelViewSet):
    queryset = Order.objects.all()
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        if self.action == 'list':
            return OrderListSerializer
        elif self.action == 'create':
            return OrderCreateSerializer
        return OrderSerializer

    def get_queryset(self):
        user = self.request.user
        queryset = Order.objects.all()
        if user.role == 'OWNER':
            pass
        elif user.role == 'MANAGER':
            store_ids = user.assigned_stores.values_list('id', flat=True)
            queryset = queryset.filter(bar_till__store_id__in=store_ids)
        else:
            bar_ids = user.assigned_bars.values_list('id', flat=True)
            queryset = queryset.filter(bar_till_id__in=bar_ids)
        status_filter = self.request.query_params.get('status', None)
        if status_filter:
            queryset = queryset.filter(status=status_filter)
        return queryset.select_related('bar_till', 'waiter').prefetch_related('items')

    @action(detail=True, methods=['post'])
    def confirm(self, request, pk=None):
        order = self.get_object()
        if order.status != 'PENDING':
            return Response({'error': 'Only pending orders can be confirmed'}, status=status.HTTP_400_BAD_REQUEST)
        order.status = 'CONFIRMED'
        order.save()
        return Response({'status': 'Order confirmed'})

    @action(detail=True, methods=['post'])
    def pay(self, request, pk=None):
        order = self.get_object()
        if order.status in ['PAID', 'VOIDED']:
            return Response({'error': 'Invalid order status'}, status=status.HTTP_400_BAD_REQUEST)
        order.status = 'PAID'
        order.paid_at = timezone.now()
        order.save()
        return Response({'status': 'Order paid'})

    @action(detail=True, methods=['post'])
    def void(self, request, pk=None):
        order = self.get_object()
        void_reason = request.data.get('void_reason')
        if not void_reason:
            return Response({'error': 'Void reason required'}, status=status.HTTP_400_BAD_REQUEST)
        order.status = 'VOIDED'
        order.void_reason = void_reason
        order.voided_by = request.user
        order.voided_at = timezone.now()
        order.save()
        return Response({'status': 'Order voided'})


class OrderItemViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = OrderItem.objects.all()
    serializer_class = OrderItemSerializer
    permission_classes = [permissions.IsAuthenticated]
