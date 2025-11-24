"""
Management command to initialize test data for the Bar/Club Management System.
Creates test users with different roles, stores, products, and sample orders.
"""

from django.core.management.base import BaseCommand
from django.db import transaction
from django.utils import timezone
from decimal import Decimal
from datetime import time

from apps.accounts.models import User
from apps.stores.models import Store, BarTill
from apps.products.models import Category, Product
from apps.inventory.models import Inventory, StockMovement, StockRequest
from apps.orders.models import Order, OrderItem
from apps.finance.models import CashUp, Expense


class Command(BaseCommand):
    help = 'Initialize test data with users, stores, products, and sample orders'

    def add_arguments(self, parser):
        parser.add_argument(
            '--clear',
            action='store_true',
            help='Clear existing data before initialization',
        )

    @transaction.atomic
    def handle(self, *args, **options):
        clear_data = options.get('clear', False)

        if clear_data:
            self.stdout.write(self.style.WARNING('Clearing existing data...'))
            OrderItem.objects.all().delete()
            Order.objects.all().delete()
            Expense.objects.all().delete()
            CashUp.objects.all().delete()
            StockRequest.objects.all().delete()
            StockMovement.objects.all().delete()
            Inventory.objects.all().delete()
            Product.objects.all().delete()
            Category.objects.all().delete()
            BarTill.objects.all().delete()
            Store.objects.all().delete()
            User.objects.all().delete()
            self.stdout.write(self.style.SUCCESS('Existing data cleared.'))

        self.stdout.write('Creating test users...')
        users = self.create_users()
        
        self.stdout.write('Creating stores...')
        stores = self.create_stores(users['owner'])
        
        self.stdout.write('Creating bars/tills...')
        bars = self.create_bars_tills(stores)
        
        self.stdout.write('Assigning staff to stores and bars...')
        self.assign_staff(users, stores, bars)
        
        self.stdout.write('Creating product categories...')
        categories = self.create_categories()
        
        self.stdout.write('Creating products...')
        products = self.create_products(categories)
        
        self.stdout.write('Creating inventory...')
        self.create_inventory(stores, bars, products)

        # self.stdout.write('Creating sample orders...')
        # self.create_sample_orders(stores[0], bars[:2], users, products)

        self.stdout.write(self.style.SUCCESS('\n' + '='*80))
        self.stdout.write(self.style.SUCCESS('Test data initialized successfully!'))
        self.stdout.write(self.style.SUCCESS('='*80))
        self.print_user_credentials(users)

    def create_users(self):
        """Create test users with different roles."""
        users = {}
        
        # Owner (Full Access)
        users['owner'] = User.objects.create_user(
            username='owner',
            email='owner@barclub.com',
            password='owner123',
            first_name='John',
            last_name='Owner',
            role=User.Role.OWNER,
            phone='+1234567890',
            is_staff=True,
            is_superuser=True,
        )
        
        # Manager
        users['manager'] = User.objects.create_user(
            username='manager',
            email='manager@barclub.com',
            password='manager123',
            first_name='Sarah',
            last_name='Manager',
            role=User.Role.MANAGER,
            phone='+1234567891',
        )
        
        # Waiters
        users['waiter1'] = User.objects.create_user(
            username='waiter1',
            email='waiter1@barclub.com',
            password='waiter123',
            first_name='Mike',
            last_name='Waiter',
            role=User.Role.WAITER,
            phone='+1234567892',
        )
        
        users['waiter2'] = User.objects.create_user(
            username='waiter2',
            email='waiter2@barclub.com',
            password='waiter123',
            first_name='Emma',
            last_name='Server',
            role=User.Role.WAITER,
            phone='+1234567893',
        )
        
        # Cashiers
        users['cashier1'] = User.objects.create_user(
            username='cashier1',
            email='cashier1@barclub.com',
            password='cashier123',
            first_name='David',
            last_name='Cashier',
            role=User.Role.CASHIER,
            phone='+1234567894',
        )
        
        users['cashier2'] = User.objects.create_user(
            username='cashier2',
            email='cashier2@barclub.com',
            password='cashier123',
            first_name='Lisa',
            last_name='Till',
            role=User.Role.CASHIER,
            phone='+1234567895',
        )
        
        # Storeman
        users['storeman'] = User.objects.create_user(
            username='storeman',
            email='storeman@barclub.com',
            password='storeman123',
            first_name='Tom',
            last_name='Inventory',
            role=User.Role.STOREMAN,
            phone='+1234567896',
        )
        
        self.stdout.write(self.style.SUCCESS(f'  Created {len(users)} users'))
        return users

    def create_stores(self, owner):
        """Create test stores."""
        stores = []
        
        store1 = Store.objects.create(
            name='Downtown Bar & Grill',
            address='123 Main Street, City Center, NY 10001',
            phone='+12125551234',
            email='downtown@barclub.com',
            tax_id='TAX-2024-001',
            owner=owner,
            is_active=True,
        )
        stores.append(store1)
        
        store2 = Store.objects.create(
            name='Uptown Night Club',
            address='456 Park Avenue, Uptown, NY 10002',
            phone='+12125555678',
            email='uptown@barclub.com',
            tax_id='TAX-2024-002',
            owner=owner,
            is_active=True,
        )
        stores.append(store2)
        
        self.stdout.write(self.style.SUCCESS(f'  Created {len(stores)} stores'))
        return stores

    def create_bars_tills(self, stores):
        """Create bars and tills for stores."""
        bars = []
        
        # Downtown Bar & Grill
        bars.append(BarTill.objects.create(
            name='Main Bar',
            type=BarTill.Type.BAR,
            location='Ground Floor',
            store=stores[0],
            opens_at=time(11, 0),
            closes_at=time(23, 0),
            is_active=True,
        ))
        
        bars.append(BarTill.objects.create(
            name='Front Till',
            type=BarTill.Type.TILL,
            location='Entrance',
            store=stores[0],
            opens_at=time(11, 0),
            closes_at=time(23, 0),
            is_active=True,
        ))
        
        bars.append(BarTill.objects.create(
            name='VIP Lounge Bar',
            type=BarTill.Type.BAR,
            location='Second Floor',
            store=stores[0],
            opens_at=time(18, 0),
            closes_at=time(2, 0),
            is_active=True,
        ))
        
        # Uptown Night Club
        bars.append(BarTill.objects.create(
            name='Dance Floor Bar',
            type=BarTill.Type.BAR,
            location='Main Hall',
            store=stores[1],
            opens_at=time(20, 0),
            closes_at=time(4, 0),
            is_active=True,
        ))
        
        bars.append(BarTill.objects.create(
            name='Rooftop Bar',
            type=BarTill.Type.BAR,
            location='Rooftop',
            store=stores[1],
            opens_at=time(19, 0),
            closes_at=time(3, 0),
            is_active=True,
        ))
        
        bars.append(BarTill.objects.create(
            name='Main Till',
            type=BarTill.Type.TILL,
            location='Ground Floor',
            store=stores[1],
            opens_at=time(20, 0),
            closes_at=time(4, 0),
            is_active=True,
        ))
        
        self.stdout.write(self.style.SUCCESS(f'  Created {len(bars)} bars/tills'))
        return bars

    def assign_staff(self, users, stores, bars):
        """Assign staff to stores and bars."""
        # Manager - assigned to first store
        users['manager'].assigned_stores.add(stores[0])
        
        # Waiters - assigned to specific bars
        users['waiter1'].assigned_stores.add(stores[0])
        users['waiter1'].assigned_bars.add(bars[0])  # Main Bar
        
        users['waiter2'].assigned_stores.add(stores[0])
        users['waiter2'].assigned_bars.add(bars[2])  # VIP Lounge Bar
        
        # Cashiers - assigned to tills
        users['cashier1'].assigned_stores.add(stores[0])
        users['cashier1'].assigned_bars.add(bars[1])  # Front Till
        
        users['cashier2'].assigned_stores.add(stores[1])
        users['cashier2'].assigned_bars.add(bars[5])  # Main Till (Uptown)
        
        # Storeman - assigned to both stores
        users['storeman'].assigned_stores.add(stores[0], stores[1])
        
        self.stdout.write(self.style.SUCCESS('  Staff assigned to stores and bars'))

    def create_categories(self):
        """Create product categories."""
        categories = []
        
        # Main categories
        beverages = Category.objects.create(
            name='Beverages',
            description='All drinks and beverages',
            is_active=True,
        )
        categories.append(beverages)
        
        # Subcategories
        beer = Category.objects.create(
            name='Beer',
            description='All types of beer',
            parent=beverages,
            is_active=True,
        )
        categories.append(beer)
        
        wine = Category.objects.create(
            name='Wine',
            description='Red, white, and rose wines',
            parent=beverages,
            is_active=True,
        )
        categories.append(wine)
        
        spirits = Category.objects.create(
            name='Spirits',
            description='Vodka, rum, whiskey, etc.',
            parent=beverages,
            is_active=True,
        )
        categories.append(spirits)
        
        cocktails = Category.objects.create(
            name='Cocktails',
            description='Mixed drinks and cocktails',
            parent=beverages,
            is_active=True,
        )
        categories.append(cocktails)
        
        soft_drinks = Category.objects.create(
            name='Soft Drinks',
            description='Non-alcoholic beverages',
            parent=beverages,
            is_active=True,
        )
        categories.append(soft_drinks)
        
        # Food category
        food = Category.objects.create(
            name='Food',
            description='Food items and snacks',
            is_active=True,
        )
        categories.append(food)
        
        appetizers = Category.objects.create(
            name='Appetizers',
            description='Starters and appetizers',
            parent=food,
            is_active=True,
        )
        categories.append(appetizers)
        
        main_courses = Category.objects.create(
            name='Main Courses',
            description='Main meals and entrees',
            parent=food,
            is_active=True,
        )
        categories.append(main_courses)
        
        self.stdout.write(self.style.SUCCESS(f'  Created {len(categories)} categories'))
        return categories

    def create_products(self, categories):
        """Create products."""
        products = []
        
        # Get categories
        beer_cat = Category.objects.get(name='Beer')
        wine_cat = Category.objects.get(name='Wine')
        spirits_cat = Category.objects.get(name='Spirits')
        cocktails_cat = Category.objects.get(name='Cocktails')
        soft_drinks_cat = Category.objects.get(name='Soft Drinks')
        appetizers_cat = Category.objects.get(name='Appetizers')
        main_courses_cat = Category.objects.get(name='Main Courses')
        
        # Beer products
        products.extend([
            Product.objects.create(
                name='Heineken',
                category=beer_cat,
                sku='BEER-001',
                price=Decimal('5.50'),
                cost=Decimal('2.50'),
                description='Premium lager beer',
                is_active=True,
            ),
            Product.objects.create(
                name='Corona Extra',
                category=beer_cat,
                sku='BEER-002',
                price=Decimal('6.00'),
                cost=Decimal('2.75'),
                description='Mexican lager',
                is_active=True,
            ),
            Product.objects.create(
                name='Guinness',
                category=beer_cat,
                sku='BEER-003',
                price=Decimal('6.50'),
                cost=Decimal('3.00'),
                description='Irish dry stout',
                is_active=True,
            ),
        ])
        
        # Wine products
        products.extend([
            Product.objects.create(
                name='House Red Wine',
                category=wine_cat,
                sku='WINE-001',
                price=Decimal('8.00'),
                cost=Decimal('3.50'),
                description='Red wine by the glass',
                is_active=True,
            ),
            Product.objects.create(
                name='House White Wine',
                category=wine_cat,
                sku='WINE-002',
                price=Decimal('8.00'),
                cost=Decimal('3.50'),
                description='White wine by the glass',
                is_active=True,
            ),
            Product.objects.create(
                name='Champagne',
                category=wine_cat,
                sku='WINE-003',
                price=Decimal('45.00'),
                cost=Decimal('20.00'),
                description='Premium champagne bottle',
                is_active=True,
            ),
        ])
        
        # Spirits
        products.extend([
            Product.objects.create(
                name='Vodka Shot',
                category=spirits_cat,
                sku='SPRT-001',
                price=Decimal('7.00'),
                cost=Decimal('2.50'),
                description='Premium vodka shot',
                is_active=True,
            ),
            Product.objects.create(
                name='Whiskey Shot',
                category=spirits_cat,
                sku='SPRT-002',
                price=Decimal('8.00'),
                cost=Decimal('3.00'),
                description='Premium whiskey shot',
                is_active=True,
            ),
            Product.objects.create(
                name='Tequila Shot',
                category=spirits_cat,
                sku='SPRT-003',
                price=Decimal('7.50'),
                cost=Decimal('2.75'),
                description='Premium tequila shot',
                is_active=True,
            ),
        ])
        
        # Cocktails
        products.extend([
            Product.objects.create(
                name='Mojito',
                category=cocktails_cat,
                sku='CKTL-001',
                price=Decimal('12.00'),
                cost=Decimal('4.00'),
                description='Rum, mint, lime, and soda',
                is_active=True,
            ),
            Product.objects.create(
                name='Margarita',
                category=cocktails_cat,
                sku='CKTL-002',
                price=Decimal('12.00'),
                cost=Decimal('4.00'),
                description='Tequila, lime juice, and triple sec',
                is_active=True,
            ),
            Product.objects.create(
                name='Cosmopolitan',
                category=cocktails_cat,
                sku='CKTL-003',
                price=Decimal('13.00'),
                cost=Decimal('4.50'),
                description='Vodka, triple sec, cranberry juice',
                is_active=True,
            ),
        ])
        
        # Soft Drinks
        products.extend([
            Product.objects.create(
                name='Coca Cola',
                category=soft_drinks_cat,
                sku='SOFT-001',
                price=Decimal('3.00'),
                cost=Decimal('0.75'),
                description='Coca Cola',
                is_active=True,
            ),
            Product.objects.create(
                name='Orange Juice',
                category=soft_drinks_cat,
                sku='SOFT-002',
                price=Decimal('4.00'),
                cost=Decimal('1.00'),
                description='Fresh orange juice',
                is_active=True,
            ),
            Product.objects.create(
                name='Water',
                category=soft_drinks_cat,
                sku='SOFT-003',
                price=Decimal('2.00'),
                cost=Decimal('0.50'),
                description='Bottled water',
                is_active=True,
            ),
        ])
        
        # Appetizers
        products.extend([
            Product.objects.create(
                name='Chicken Wings',
                category=appetizers_cat,
                sku='FOOD-001',
                price=Decimal('12.00'),
                cost=Decimal('5.00'),
                description='Spicy buffalo wings',
                is_active=True,
            ),
            Product.objects.create(
                name='Nachos',
                category=appetizers_cat,
                sku='FOOD-002',
                price=Decimal('10.00'),
                cost=Decimal('4.00'),
                description='Loaded nachos with cheese',
                is_active=True,
            ),
            Product.objects.create(
                name='Mozzarella Sticks',
                category=appetizers_cat,
                sku='FOOD-003',
                price=Decimal('9.00'),
                cost=Decimal('3.50'),
                description='Fried mozzarella sticks',
                is_active=True,
            ),
        ])
        
        # Main Courses
        products.extend([
            Product.objects.create(
                name='Burger & Fries',
                category=main_courses_cat,
                sku='FOOD-101',
                price=Decimal('15.00'),
                cost=Decimal('6.00'),
                description='Classic burger with fries',
                is_active=True,
            ),
            Product.objects.create(
                name='Steak',
                category=main_courses_cat,
                sku='FOOD-102',
                price=Decimal('28.00'),
                cost=Decimal('12.00'),
                description='Grilled ribeye steak',
                is_active=True,
            ),
            Product.objects.create(
                name='Caesar Salad',
                category=main_courses_cat,
                sku='FOOD-103',
                price=Decimal('12.00'),
                cost=Decimal('4.50'),
                description='Fresh Caesar salad',
                is_active=True,
            ),
        ])
        
        self.stdout.write(self.style.SUCCESS(f'  Created {len(products)} products'))
        return products

    def create_inventory(self, stores, bars, products):
        """Create inventory records."""
        inventory_count = 0

        # Create inventory for all products
        for store in stores:
            for bar in store.bars.all():
                for product in products:
                    # Set different stock levels for variety
                    if 'beer' in product.sku.lower():
                        quantity = 50
                        minimum_quantity = 20
                    elif 'wine' in product.sku.lower() or 'spirits' in product.sku.lower():
                        quantity = 30
                        minimum_quantity = 10
                    elif 'food' in product.sku.lower():
                        quantity = 25
                        minimum_quantity = 10
                    else:
                        quantity = 40
                        minimum_quantity = 15
                    
                    Inventory.objects.create(
                        product=product,
                        location_type=Inventory.LocationType.BAR_TILL,
                        bar_till=bar,
                        quantity=quantity,
                        minimum_quantity=minimum_quantity,
                    )
                    inventory_count += 1
        
        self.stdout.write(self.style.SUCCESS(f'  Created {inventory_count} inventory records'))

    def create_sample_orders(self, store, bars, users, products):
        """Create sample orders."""
        orders_count = 0
        
        # Order 1: Pending order from waiter1
        order1 = Order.objects.create(
            store=store,
            bar_till=bars[0],
            waiter=users['waiter1'],
            order_type=Order.OrderType.DINE_IN,
            table_number='T-12',
            status=Order.Status.PENDING,
            subtotal=Decimal('0'),
            tax=Decimal('0'),
            total=Decimal('0'),
        )
        
        # Add items to order1
        beer = Product.objects.get(sku='BEER-001')
        mojito = Product.objects.get(sku='CKTL-001')
        wings = Product.objects.get(sku='FOOD-001')
        
        OrderItem.objects.create(order=order1, product=beer, quantity=2, unit_price=beer.price)
        OrderItem.objects.create(order=order1, product=mojito, quantity=1, unit_price=mojito.price)
        OrderItem.objects.create(order=order1, product=wings, quantity=1, unit_price=wings.price)
        
        order1.calculate_totals()
        order1.save()
        orders_count += 1
        
        # Order 2: Confirmed order
        order2 = Order.objects.create(
            store=store,
            bar_till=bars[0],
            waiter=users['waiter1'],
            order_type=Order.OrderType.DINE_IN,
            table_number='T-5',
            status=Order.Status.CONFIRMED,
            subtotal=Decimal('0'),
            tax=Decimal('0'),
            total=Decimal('0'),
        )
        
        burger = Product.objects.get(sku='FOOD-101')
        coke = Product.objects.get(sku='SOFT-001')
        
        OrderItem.objects.create(order=order2, product=burger, quantity=1, unit_price=burger.price)
        OrderItem.objects.create(order=order2, product=coke, quantity=1, unit_price=coke.price)
        
        order2.calculate_totals()
        order2.save()
        orders_count += 1
        
        # Order 3: Paid order
        order3 = Order.objects.create(
            store=store,
            bar_till=bars[1],
            cashier=users['cashier1'],
            order_type=Order.OrderType.TAKE_AWAY,
            status=Order.Status.PAID,
            payment_method=Order.PaymentMethod.CARD,
            subtotal=Decimal('0'),
            tax=Decimal('0'),
            total=Decimal('0'),
            paid_at=timezone.now(),
        )
        
        wine = Product.objects.get(sku='WINE-001')
        nachos = Product.objects.get(sku='FOOD-002')
        
        OrderItem.objects.create(order=order3, product=wine, quantity=2, unit_price=wine.price)
        OrderItem.objects.create(order=order3, product=nachos, quantity=1, unit_price=nachos.price)
        
        order3.calculate_totals()
        order3.save()
        orders_count += 1
        
        self.stdout.write(self.style.SUCCESS(f'  Created {orders_count} sample orders'))

    def print_user_credentials(self, users):
        """Print user credentials for testing."""
        self.stdout.write('\n' + self.style.SUCCESS('TEST USER CREDENTIALS:'))
        self.stdout.write(self.style.SUCCESS('-' * 80))
        
        credentials = [
            ('OWNER (Full Access)', 'owner', 'owner123', 'All stores and features'),
            ('MANAGER', 'manager', 'manager123', 'Downtown Bar & Grill'),
            ('WAITER 1', 'waiter1', 'waiter123', 'Main Bar (Downtown)'),
            ('WAITER 2', 'waiter2', 'waiter123', 'VIP Lounge Bar (Downtown)'),
            ('CASHIER 1', 'cashier1', 'cashier123', 'Front Till (Downtown)'),
            ('CASHIER 2', 'cashier2', 'cashier123', 'Main Till (Uptown)'),
            ('STOREMAN', 'storeman', 'storeman123', 'Both stores - Inventory'),
        ]
        
        for role, username, password, access in credentials:
            self.stdout.write(
                f'{self.style.HTTP_INFO(role):25} | '
                f'Username: {self.style.WARNING(username):15} | '
                f'Password: {self.style.WARNING(password):15} | '
                f'{access}'
            )
        
        self.stdout.write(self.style.SUCCESS('-' * 80))
        self.stdout.write(self.style.SUCCESS('\nYou can now login with any of these credentials to test different dashboards!'))
        self.stdout.write(self.style.SUCCESS('API Docs: http://127.0.0.1:8000/api/docs/'))
        self.stdout.write(self.style.SUCCESS('Frontend: http://localhost:3000/\n'))
