"""
Management command to create test data for development.
"""

from django.core.management.base import BaseCommand
from django.contrib.auth import get_user_model
from apps.stores.models import Store, BarTill
from apps.products.models import Category, Product
from apps.orders.models import Order, OrderItem
from apps.inventory.models import Inventory, StockMovement
from apps.finance.models import CashUp, Expense
from decimal import Decimal
from django.utils import timezone

User = get_user_model()


class Command(BaseCommand):
    help = 'Creates test data for development'

    def handle(self, *args, **options):
        self.stdout.write(self.style.SUCCESS('Creating test data...'))

        # Get admin user
        admin = User.objects.get(username='admin')

        # Create additional users
        manager = User.objects.create_user(
            username='manager1',
            email='manager@example.com',
            password='manager123',
            role='MANAGER',
            first_name='John',
            last_name='Manager'
        )

        waiter = User.objects.create_user(
            username='waiter1',
            email='waiter@example.com',
            password='waiter123',
            role='WAITER',
            first_name='Jane',
            last_name='Waiter'
        )

        cashier = User.objects.create_user(
            username='cashier1',
            email='cashier@example.com',
            password='cashier123',
            role='CASHIER',
            first_name='Bob',
            last_name='Cashier'
        )

        self.stdout.write(self.style.SUCCESS('Users created'))

        # Create store
        store = Store.objects.create(
            name='The Space',
            owner=admin,
            address='123 Main Street, Kampala',
            phone='+256700123456',
            email='store@thespace.com',
            tax_id='TIN123456789'
        )

        store2 = Store.objects.create(
            name='The Space Downtown',
            owner=admin,
            address='456 Central Avenue, Kampala',
            phone='+256700654321',
            email='downtown@thespace.com',
            tax_id='TIN987654321'
        )

        self.stdout.write(self.style.SUCCESS('Stores created'))

        # Assign users to stores
        manager.assigned_stores.add(store, store2)
        waiter.assigned_stores.add(store)
        cashier.assigned_stores.add(store)

        # Create bars/tills
        bar1 = BarTill.objects.create(
            name='Main Bar',
            store=store,
            type='BAR',
            location='Ground Floor',
            opens_at='18:00',
            closes_at='03:00'
        )

        bar2 = BarTill.objects.create(
            name='VIP Lounge',
            store=store,
            type='BAR',
            location='First Floor',
            opens_at='20:00',
            closes_at='04:00'
        )

        till1 = BarTill.objects.create(
            name='Main Till',
            store=store,
            type='TILL',
            location='Entrance',
            opens_at='18:00',
            closes_at='03:00'
        )

        self.stdout.write(self.style.SUCCESS('Bars/Tills created'))

        # Assign bars to users
        waiter.assigned_bars.add(bar1, bar2)
        cashier.assigned_bars.add(till1)

        # Create categories
        drinks = Category.objects.create(
            name='Drinks',
            description='All beverages',
            order=1
        )

        alcohol = Category.objects.create(
            name='Alcoholic Drinks',
            description='All alcoholic beverages',
            parent=drinks,
            order=1
        )

        beer = Category.objects.create(
            name='Beer',
            description='All beers',
            parent=alcohol,
            order=1
        )

        spirits = Category.objects.create(
            name='Spirits',
            description='All spirits',
            parent=alcohol,
            order=2
        )

        soft_drinks = Category.objects.create(
            name='Soft Drinks',
            description='Non-alcoholic drinks',
            parent=drinks,
            order=2
        )

        food = Category.objects.create(
            name='Food',
            description='All food items',
            order=2
        )

        self.stdout.write(self.style.SUCCESS('Categories created'))

        # Create products
        products_data = [
            ('Nile Special', beer, '30000', '20000', 'BEER001'),
            ('Bell Lager', beer, '28000', '18000', 'BEER002'),
            ('Tusker Lager', beer, '32000', '22000', 'BEER003'),
            ('Johnnie Walker Black', spirits, '180000', '120000', 'SPIRIT001'),
            ('Smirnoff Vodka', spirits, '120000', '80000', 'SPIRIT002'),
            ('Coca Cola', soft_drinks, '5000', '3000', 'SOFT001'),
            ('Fanta Orange', soft_drinks, '5000', '3000', 'SOFT002'),
            ('Water 500ml', soft_drinks, '2000', '1000', 'SOFT003'),
            ('Chicken Wings', food, '35000', '20000', 'FOOD001'),
            ('Fish and Chips', food, '40000', '25000', 'FOOD002'),
        ]

        products = []
        for name, category, price, cost, barcode in products_data:
            product = Product.objects.create(
                name=name,
                category=category,
                price=Decimal(price),
                cost=Decimal(cost),
                barcode=barcode
            )
            products.append(product)

        self.stdout.write(self.style.SUCCESS('Products created'))

        # Create inventory for store
        for product in products:
            Inventory.objects.create(
                product=product,
                location_type='STORE',
                store=store,
                quantity=100,
                minimum_quantity=20
            )

        # Create inventory for bars
        for product in products[:5]:  # Only alcoholic drinks in bars
            Inventory.objects.create(
                product=product,
                location_type='BAR',
                bar_till=bar1,
                quantity=50,
                minimum_quantity=10
            )
            Inventory.objects.create(
                product=product,
                location_type='BAR',
                bar_till=bar2,
                quantity=30,
                minimum_quantity=10
            )

        self.stdout.write(self.style.SUCCESS('Inventory created'))

        # Create stock movements
        StockMovement.objects.create(
            product=products[0],
            movement_type='IN',
            quantity=100,
            from_store=None,
            to_store=store,
            reason='Initial stock',
            performed_by=admin
        )

        StockMovement.objects.create(
            product=products[0],
            movement_type='TRANSFER',
            quantity=50,
            from_store=store,
            to_bar_till=bar1,
            reason='Stock transfer to Main Bar',
            performed_by=manager
        )

        self.stdout.write(self.style.SUCCESS('Stock movements created'))

        # Create sample orders
        order1 = Order.objects.create(
            bar_till=bar1,
            waiter=waiter,
            customer_name='John Doe',
            table_number='5',
            payment_method='CASH',
            subtotal=Decimal('90000'),
            tax=Decimal('0'),
            discount=Decimal('0'),
            total=Decimal('90000'),
            status='PAID',
            paid_at=timezone.now()
        )

        OrderItem.objects.create(
            order=order1,
            product=products[0],  # Nile Special
            quantity=3,
            unit_price=products[0].price
        )

        self.stdout.write(self.style.SUCCESS('Orders created'))

        # Create cash-up
        CashUp.objects.create(
            bar_till=bar1,
            date=timezone.now().date(),
            shift_start=timezone.now() - timezone.timedelta(hours=6),
            shift_end=timezone.now(),
            expected_cash=Decimal('500000'),
            expected_mobile_money=Decimal('200000'),
            expected_card=Decimal('100000'),
            actual_cash=Decimal('498000'),
            actual_mobile_money=Decimal('200000'),
            actual_card=Decimal('100000'),
            variance_reason='Minor discrepancy',
            performed_by=cashier
        )

        self.stdout.write(self.style.SUCCESS('Cash-up created'))

        # Create expenses
        Expense.objects.create(
            store=store,
            category='UTILITIES',
            amount=Decimal('500000'),
            description='Monthly electricity bill',
            expense_date=timezone.now().date(),
            is_approved=True,
            approved_by=admin,
            recorded_by=manager
        )

        Expense.objects.create(
            store=store,
            category='SUPPLIES',
            amount=Decimal('150000'),
            description='Cleaning supplies',
            expense_date=timezone.now().date(),
            is_approved=False,
            recorded_by=manager
        )

        self.stdout.write(self.style.SUCCESS('Expenses created'))

        self.stdout.write(self.style.SUCCESS('Test data creation completed!'))
        self.stdout.write(self.style.SUCCESS(''))
        self.stdout.write(self.style.SUCCESS('Login credentials:'))
        self.stdout.write(self.style.SUCCESS('  Admin:   username=admin,    password=admin123'))
        self.stdout.write(self.style.SUCCESS('  Manager: username=manager1, password=manager123'))
        self.stdout.write(self.style.SUCCESS('  Waiter:  username=waiter1,  password=waiter123'))
        self.stdout.write(self.style.SUCCESS('  Cashier: username=cashier1, password=cashier123'))
