"""
Celery tasks for analytics and reporting.
"""

from celery import shared_task
from django.utils import timezone
from datetime import timedelta
from django.db.models import Sum, Count, Avg, F
from apps.orders.models import Order
from apps.finance.models import CashUp, Expense
from apps.websockets.utils import broadcast_sales_update
from decimal import Decimal


@shared_task
def generate_daily_sales_report():
    """
    Generate daily sales report for all stores.
    Runs at midnight via Celery Beat.
    """
    yesterday = (timezone.now() - timedelta(days=1)).date()

    # Get all paid orders from yesterday
    orders = Order.objects.filter(
        status='PAID',
        paid_at__date=yesterday
    )

    # Calculate totals by store
    from apps.stores.models import Store
    stores = Store.objects.filter(is_active=True)

    reports = []
    for store in stores:
        store_orders = orders.filter(bar_till__store=store)

        report = {
            'store_id': store.id,
            'store_name': store.name,
            'date': str(yesterday),
            'total_orders': store_orders.count(),
            'total_revenue': store_orders.aggregate(total=Sum('total'))['total'] or Decimal('0'),
            'total_discount': store_orders.aggregate(total=Sum('discount'))['total'] or Decimal('0'),
            'avg_order_value': store_orders.aggregate(avg=Avg('total'))['avg'] or Decimal('0'),
            'payment_methods': {},
        }

        # Break down by payment method
        for method in ['CASH', 'MOBILE_MONEY', 'CARD']:
            method_orders = store_orders.filter(payment_method=method)
            report['payment_methods'][method] = {
                'count': method_orders.count(),
                'total': method_orders.aggregate(total=Sum('total'))['total'] or Decimal('0')
            }

        reports.append(report)

        # Broadcast sales update via WebSocket
        broadcast_sales_update({
            'report_type': 'daily',
            'date': str(yesterday),
            'stats': report
        }, store_id=store.id)

    return f'Generated daily sales reports for {len(reports)} stores'


@shared_task
def calculate_hourly_sales():
    """
    Calculate sales for the current hour and broadcast to dashboards.
    Can be called on-demand or scheduled.
    """
    now = timezone.now()
    hour_start = now.replace(minute=0, second=0, microsecond=0)

    orders = Order.objects.filter(
        status='PAID',
        paid_at__gte=hour_start,
        paid_at__lt=hour_start + timedelta(hours=1)
    )

    from apps.stores.models import Store
    stores = Store.objects.filter(is_active=True)

    for store in stores:
        store_orders = orders.filter(bar_till__store=store)

        stats = {
            'period': 'hourly',
            'hour': hour_start.strftime('%Y-%m-%d %H:00'),
            'total_orders': store_orders.count(),
            'total_revenue': float(store_orders.aggregate(total=Sum('total'))['total'] or 0),
            'items_sold': store_orders.aggregate(items=Sum('items__quantity'))['items'] or 0
        }

        broadcast_sales_update(stats, store_id=store.id)

    return 'Calculated hourly sales'


@shared_task
def analyze_product_performance(days=30):
    """
    Analyze product sales performance over a period.
    """
    cutoff_date = timezone.now() - timedelta(days=days)

    from apps.orders.models import OrderItem
    from apps.products.models import Product

    # Get top selling products
    top_products = OrderItem.objects.filter(
        order__status='PAID',
        order__paid_at__gte=cutoff_date
    ).values(
        'product_id',
        'product__name'
    ).annotate(
        total_quantity=Sum('quantity'),
        total_revenue=Sum(F('quantity') * F('unit_price')),
        order_count=Count('order', distinct=True)
    ).order_by('-total_revenue')[:20]

    return {
        'period_days': days,
        'top_products': list(top_products)
    }
