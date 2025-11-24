"""
Views for finance app.
"""

from rest_framework import viewsets, permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import CashUp, Expense, Receipt
from .serializers import CashUpSerializer, CashUpListSerializer, ExpenseSerializer, ExpenseListSerializer, ReceiptSerializer


class CashUpViewSet(viewsets.ModelViewSet):
    queryset = CashUp.objects.all()
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        if self.action == 'list':
            return CashUpListSerializer
        return CashUpSerializer

    def perform_create(self, serializer):
        serializer.save(performed_by=self.request.user)


class ExpenseViewSet(viewsets.ModelViewSet):
    queryset = Expense.objects.all()
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        if self.action == 'list':
            return ExpenseListSerializer
        return ExpenseSerializer

    def perform_create(self, serializer):
        serializer.save(recorded_by=self.request.user)

    @action(detail=True, methods=['post'])
    def approve(self, request, pk=None):
        expense = self.get_object()
        if expense.is_approved:
            return Response({'error': 'Expense already approved'}, status=status.HTTP_400_BAD_REQUEST)
        if request.user.role not in ['OWNER', 'MANAGER']:
            return Response({'error': 'Only owners and managers can approve expenses'}, status=status.HTTP_403_FORBIDDEN)
        expense.is_approved = True
        expense.approved_by = request.user
        expense.save()
        return Response({'status': 'Expense approved'})


class ReceiptViewSet(viewsets.ModelViewSet):
    queryset = Receipt.objects.all()
    serializer_class = ReceiptSerializer
    permission_classes = [permissions.IsAuthenticated]

    @action(detail=True, methods=['post'])
    def print_receipt(self, request, pk=None):
        receipt = self.get_object()
        receipt.print_receipt()
        return Response({'status': 'Receipt printed', 'printed_count': receipt.printed_count})
