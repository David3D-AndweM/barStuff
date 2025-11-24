# Bar/Club Management System - Backend

## Overview

Enterprise-grade Django REST API backend for managing bar, club, and nightclub operations. Built with Django 5.0, Django REST Framework, Django Channels for WebSockets, and Celery for background tasks.

## Technology Stack

- **Framework**: Django 5.0.1
- **API**: Django REST Framework 3.14.0
- **Authentication**: JWT (djangorestframework-simplejwt)
- **Real-time**: Django Channels 4.0.0 with Redis
- **Background Tasks**: Celery 5.3.6 with Redis broker
- **Database**: PostgreSQL (production) / SQLite (development)
- **Documentation**: drf-spectacular (OpenAPI/Swagger)
- **ASGI Server**: Daphne

## Features Implemented

### ✅ Core Functionality
- Custom User model with role-based access (Owner, Manager, Waiter, Cashier, Storeman)
- Multi-store/branch management
- Bar/Till management with operating hours
- Product catalog with categories and pricing
- Order management (Pending → Confirmed → Paid, with void support)
- Inventory tracking (store-level and bar-level)
- Stock movements and requests
- Cash-up/reconciliation system
- Expense tracking and approval workflow
- Receipt management

### ✅ Security & Auditing
- Immutable audit logs for all critical operations
- Suspicious activity detection engine
- Role-based permissions on all endpoints
- JWT token authentication

### ✅ Offline Sync
- Sync queue for offline data
- Conflict resolution strategies
- Sync logs and monitoring

### ✅ Real-time Features (WebSockets)
- Dashboard updates (orders, inventory, sales)
- User notifications
- Inventory alerts
- Suspicious activity alerts
- Sync status updates

### ✅ Background Tasks (Celery)
- Hourly low stock checks
- Daily sales report generation
- Suspicious activity monitoring (every 30 minutes)
- Sync queue processing (every 5 minutes)
- Monthly audit log cleanup

## Project Structure

```
backend/
├── config/                  # Django settings and configuration
│   ├── settings.py         # Main settings
│   ├── urls.py            # Root URL configuration
│   ├── asgi.py            # ASGI config for WebSockets
│   ├── celery.py          # Celery configuration
│   └── wsgi.py            # WSGI config
├── apps/                   # Django applications
│   ├── accounts/          # User management
│   ├── stores/            # Store and BarTill models
│   ├── products/          # Product catalog
│   ├── orders/            # Order processing
│   ├── inventory/         # Stock management
│   ├── finance/           # Financial tracking
│   ├── security/          # Audit logs and alerts
│   ├── sync/              # Offline sync
│   ├── analytics/         # Reporting (tasks only)
│   ├── websockets/        # WebSocket consumers
│   └── urls.py            # API router
├── static/                # Static files
├── media/                 # User uploads
└── manage.py              # Django management
```

## Installation

### Prerequisites
- Python 3.12+
- PostgreSQL (for production)
- Redis (for Channels and Celery)

### Setup

1. **Install dependencies**:
```bash
pip install -r requirements.txt
```

2. **Configure environment** (create `.env` file):
```env
SECRET_KEY=your-secret-key-here
DEBUG=True
DATABASE_URL=postgresql://user:password@localhost:5432/barclub
REDIS_URL=redis://localhost:6379/0
ALLOWED_HOSTS=localhost,127.0.0.1
```

3. **Run migrations**:
```bash
python manage.py migrate
```

4. **Create superuser**:
```bash
python manage.py createsuperuser
```

5. **Load test data** (optional):
```bash
python manage.py create_test_data
```

## Running the Application

### Development Server (with WebSocket support)
```bash
python manage.py runserver
```
The server runs on `http://localhost:8000` using Daphne (ASGI).

### Celery Worker (background tasks)
```bash
celery -A config worker --loglevel=info
```

### Celery Beat (scheduled tasks)
```bash
celery -A config beat --loglevel=info
```

### Redis (required for Channels and Celery)
```bash
redis-server
```

## API Documentation

### Interactive API Docs
- **Swagger UI**: http://localhost:8000/api/docs/
- **OpenAPI Schema**: http://localhost:8000/api/schema/

### Authentication

Obtain JWT token:
```bash
POST /api/token/
{
  "username": "admin",
  "password": "admin123"
}
```

Response:
```json
{
  "access": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "refresh": "eyJ0eXAiOiJKV1QiLCJhbGc..."
}
```

Use the access token in subsequent requests:
```bash
Authorization: Bearer eyJ0eXAiOiJKV1QiLCJhbGc...
```

### API Endpoints

#### Users
- `GET /api/users/` - List all users
- `POST /api/users/` - Create user
- `GET /api/users/{id}/` - Get user details
- `PUT /api/users/{id}/` - Update user
- `DELETE /api/users/{id}/` - Delete user
- `GET /api/users/me/` - Get current user profile
- `POST /api/users/{id}/activate/` - Activate user
- `POST /api/users/{id}/deactivate/` - Deactivate user

#### Stores
- `GET /api/stores/` - List stores
- `POST /api/stores/` - Create store
- `GET /api/stores/{id}/` - Get store details
- `GET /api/stores/{id}/bars_tills/` - Get bars/tills for store

#### Bars/Tills
- `GET /api/bars-tills/` - List bars/tills
- `POST /api/bars-tills/` - Create bar/till
- `GET /api/bars-tills/{id}/` - Get bar/till details

#### Products
- `GET /api/products/` - List products (supports filtering)
- `POST /api/products/` - Create product
- `GET /api/products/{id}/` - Get product details
- Query params: `?active=true`, `?category=1`, `?search=beer`

#### Categories
- `GET /api/categories/` - List categories
- `GET /api/categories/tree/` - Get category hierarchy

#### Orders
- `GET /api/orders/` - List orders (filtered by permissions)
- `POST /api/orders/` - Create order
- `GET /api/orders/{id}/` - Get order details
- `POST /api/orders/{id}/confirm/` - Confirm order
- `POST /api/orders/{id}/pay/` - Mark order as paid
- `POST /api/orders/{id}/void/` - Void order

#### Inventory
- `GET /api/inventory/` - List inventory
- `GET /api/inventory/low_stock/` - Get low stock items
- `POST /api/inventory/` - Create/update inventory

#### Stock Movements
- `GET /api/stock-movements/` - List stock movements
- `POST /api/stock-movements/` - Record stock movement

#### Stock Requests
- `GET /api/stock-requests/` - List stock requests
- `POST /api/stock-requests/` - Create stock request
- `POST /api/stock-requests/{id}/approve/` - Approve request
- `POST /api/stock-requests/{id}/reject/` - Reject request
- `POST /api/stock-requests/{id}/fulfill/` - Mark as fulfilled

#### Finance
- `GET /api/cash-ups/` - List cash-ups
- `POST /api/cash-ups/` - Create cash-up
- `GET /api/expenses/` - List expenses
- `POST /api/expenses/` - Create expense
- `POST /api/expenses/{id}/approve/` - Approve expense
- `GET /api/receipts/` - List receipts
- `POST /api/receipts/{id}/print_receipt/` - Print receipt

#### Security
- `GET /api/audit-logs/` - List audit logs (Owner/Manager only)
- `GET /api/suspicious-activities/` - List suspicious activities
- `POST /api/suspicious-activities/{id}/investigate/` - Start investigation
- `POST /api/suspicious-activities/{id}/resolve/` - Resolve activity
- `POST /api/suspicious-activities/{id}/mark_false_positive/` - Mark as false positive

#### Sync
- `GET /api/sync-queue/` - List sync queue
- `POST /api/sync-queue/{id}/retry/` - Retry failed sync
- `POST /api/sync-queue/{id}/resolve_conflict/` - Resolve conflict
- `GET /api/sync-logs/` - List sync logs

## WebSocket Endpoints

### Dashboard (Real-time updates)
```
ws://localhost:8000/ws/dashboard/
ws://localhost:8000/ws/dashboard/store/{store_id}/
ws://localhost:8000/ws/dashboard/bar/{bar_till_id}/
```

**Events broadcasted**:
- `order_created` - New order created
- `order_updated` - Order status changed
- `inventory_alert` - Low stock alert
- `cash_up_completed` - Cash-up finished
- `suspicious_activity` - Security alert
- `sync_status` - Sync progress update
- `sales_update` - Sales statistics update

### Notifications (User-specific)
```
ws://localhost:8000/ws/notifications/
```

**Events broadcasted**:
- `notification` - General notification
- `stock_request_update` - Stock request status changed
- `expense_approval` - Expense approved/rejected

## Test Accounts

Created by `create_test_data` command:

| Role     | Username   | Password    | Description               |
|----------|------------|-------------|---------------------------|
| Owner    | admin      | admin123    | Full system access        |
| Manager  | manager1   | manager123  | Multi-store management    |
| Waiter   | waiter1    | waiter123   | Bar/table service         |
| Cashier  | cashier1   | cashier123  | Till operations           |

## Background Tasks (Celery)

### Scheduled Tasks
- **Hourly**: Check for low stock items
- **Every 30 minutes**: Analyze suspicious activities
- **Every 5 minutes**: Process offline sync queue
- **Daily (midnight)**: Generate sales reports
- **Monthly**: Audit log maintenance

### Manual Tasks
You can trigger tasks manually:
```python
from apps.inventory.tasks import check_low_stock
check_low_stock.delay()
```

## Database Models

### Key Models
- **User**: Custom user with roles and store/bar assignments
- **Store**: Physical store/branch location
- **BarTill**: Bar counter or till within a store
- **Product**: Product/item for sale
- **Order**: Customer order with items
- **Inventory**: Stock levels by location
- **CashUp**: End-of-shift cash reconciliation
- **Expense**: Business expenses
- **AuditLog**: Immutable audit trail
- **SuspiciousActivity**: Security alerts
- **SyncQueue**: Offline sync queue

## Security Features

1. **Authentication**: JWT tokens with refresh
2. **Authorization**: Role-based permissions on all endpoints
3. **Audit Trail**: All critical actions logged immutably
4. **Theft Detection**: Automated suspicious activity monitoring
5. **Data Validation**: Comprehensive serializer validation

## Performance Optimization

- Database query optimization with `select_related()` and `prefetch_related()`
- List serializers for lightweight responses
- Indexed database fields for common queries
- Background task processing with Celery
- Redis caching for WebSocket channels

## Production Deployment

### Checklist
1. Set `DEBUG=False`
2. Configure PostgreSQL database
3. Set strong `SECRET_KEY`
4. Configure `ALLOWED_HOSTS`
5. Set up Redis for production
6. Configure Gunicorn/Daphne for ASGI
7. Set up Celery workers as services
8. Configure Nginx reverse proxy
9. Enable HTTPS
10. Set up monitoring and logging

### Environment Variables
```env
SECRET_KEY=production-secret-key
DEBUG=False
DATABASE_URL=postgresql://user:pass@host:5432/dbname
REDIS_URL=redis://host:6379/0
ALLOWED_HOSTS=yourdomain.com,www.yourdomain.com
CORS_ALLOWED_ORIGINS=https://yourdomain.com
```

## Testing

Run tests:
```bash
python manage.py test
```

Check code coverage:
```bash
coverage run --source='.' manage.py test
coverage report
```

## Admin Interface

Access the Django admin at: http://localhost:8000/admin/

All models are registered with comprehensive admin interfaces including:
- Custom list displays
- Search and filter options
- Inline editing
- Readonly fields for calculated values

## Next Steps

### Backend Enhancements
1. Add unit and integration tests
2. Implement advanced analytics endpoints
3. Add email notifications
4. Implement PDF receipt generation
5. Add bulk import/export functionality
6. Implement rate limiting
7. Add comprehensive logging
8. Set up error tracking (Sentry)

### Frontend Development
1. Build Flutter mobile app
2. Create Flutter web admin panel
3. Implement offline-first architecture with local database
4. Build real-time dashboard with WebSocket integration
5. Create reporting and analytics dashboards

## Support

For issues and questions:
- Check the API documentation at `/api/docs/`
- Review the codebase documentation
- Check Django logs for errors
- Monitor Celery task execution

## License

Proprietary - The Space Bar/Club Management System
