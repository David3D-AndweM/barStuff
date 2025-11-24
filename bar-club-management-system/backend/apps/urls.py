"""
API URL Configuration for all apps.
"""

from django.urls import path, include
from rest_framework.routers import DefaultRouter

# Import viewsets from all apps
from apps.accounts.views import UserViewSet
from apps.stores.views import StoreViewSet, BarTillViewSet
from apps.products.views import CategoryViewSet, ProductViewSet
from apps.orders.views import OrderViewSet, OrderItemViewSet
from apps.inventory.views import InventoryViewSet, StockMovementViewSet, StockRequestViewSet
from apps.finance.views import CashUpViewSet, ExpenseViewSet, ReceiptViewSet
from apps.security.views import AuditLogViewSet, SuspiciousActivityViewSet
from apps.sync.views import SyncQueueViewSet, SyncLogViewSet

# Create router
router = DefaultRouter()

# Register viewsets
router.register(r'users', UserViewSet, basename='user')
router.register(r'stores', StoreViewSet, basename='store')
router.register(r'bars-tills', BarTillViewSet, basename='bartill')
router.register(r'categories', CategoryViewSet, basename='category')
router.register(r'products', ProductViewSet, basename='product')
router.register(r'orders', OrderViewSet, basename='order')
router.register(r'order-items', OrderItemViewSet, basename='orderitem')
router.register(r'inventory', InventoryViewSet, basename='inventory')
router.register(r'stock-movements', StockMovementViewSet, basename='stockmovement')
router.register(r'stock-requests', StockRequestViewSet, basename='stockrequest')
router.register(r'cash-ups', CashUpViewSet, basename='cashup')
router.register(r'expenses', ExpenseViewSet, basename='expense')
router.register(r'receipts', ReceiptViewSet, basename='receipt')
router.register(r'audit-logs', AuditLogViewSet, basename='auditlog')
router.register(r'suspicious-activities', SuspiciousActivityViewSet, basename='suspiciousactivity')
router.register(r'sync-queue', SyncQueueViewSet, basename='syncqueue')
router.register(r'sync-logs', SyncLogViewSet, basename='synclog')

urlpatterns = [
    path('api/', include(router.urls)),
]
