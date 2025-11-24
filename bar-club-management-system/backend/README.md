# Backend - Bar/Club Management System

Django REST Framework backend for the Bar/Club Management System.

## Technology Stack

- **Framework:** Django 5.0+
- **API:** Django REST Framework 3.14+
- **Database:** PostgreSQL 14+
- **Real-time:** Django Channels 4.0+ with Redis
- **Background Jobs:** Celery 5.3+ with Redis
- **Authentication:** JWT (Simple JWT)
- **Documentation:** drf-spectacular (OpenAPI/Swagger)

## Project Structure

```
backend/
├── config/                 # Django project settings
│   ├── settings.py
│   ├── urls.py
│   ├── asgi.py
│   └── wsgi.py
├── apps/                   # Django applications
│   ├── accounts/          # User management & authentication
│   ├── stores/            # Store management
│   ├── products/          # Product catalog
│   ├── orders/            # Order management
│   ├── inventory/         # Inventory management
│   ├── finance/           # Financial management
│   ├── analytics/         # Performance analytics
│   ├── security/          # Theft detection & audit logs
│   └── sync/              # Offline sync mechanism
├── core/                   # Shared utilities
│   ├── models.py          # Base models
│   ├── permissions.py     # Custom permissions
│   ├── pagination.py      # Custom pagination
│   └── exceptions.py      # Custom exceptions
├── requirements.txt        # Python dependencies
├── .env.example           # Environment variables template
├── manage.py              # Django management script
└── README.md              # This file
```

## Setup Instructions

### Prerequisites

- Python 3.11+
- PostgreSQL 14+
- Redis 7+

### Local Development Setup

1. **Clone the repository**
   ```bash
   cd bar-club-management-system/backend
   ```

2. **Create virtual environment**
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. **Install dependencies**
   ```bash
   pip install -r requirements.txt
   ```

4. **Set up environment variables**
   ```bash
   cp .env.example .env
   # Edit .env with your configuration
   ```

5. **Create database**
   ```bash
   # Using PostgreSQL command line
   createdb barclub_db
   createuser barclub_user -P  # You'll be prompted for password
   ```

6. **Run migrations**
   ```bash
   python manage.py migrate
   ```

7. **Create superuser**
   ```bash
   python manage.py createsuperuser
   ```

8. **Run development server**
   ```bash
   python manage.py runserver
   ```

   The API will be available at `http://localhost:8000`

### Run with Docker

Alternatively, use Docker Compose (recommended):

```bash
cd deployment/docker
docker-compose up -d
```

## Running Celery

In separate terminals:

**Celery Worker:**
```bash
celery -A config worker -l info
```

**Celery Beat (scheduled tasks):**
```bash
celery -A config beat -l info
```

## Running Tests

**Run all tests:**
```bash
pytest
```

**Run with coverage:**
```bash
pytest --cov=. --cov-report=html
```

**Run specific test file:**
```bash
pytest apps/orders/tests/test_models.py
```

## API Documentation

Once the server is running, access the API documentation:

- **Swagger UI:** `http://localhost:8000/api/schema/swagger-ui/`
- **ReDoc:** `http://localhost:8000/api/schema/redoc/`
- **OpenAPI Schema:** `http://localhost:8000/api/schema/`

## Django Admin

Access the Django admin interface:

`http://localhost:8000/admin/`

## Key Features

### Authentication
- JWT token-based authentication
- Role-based access control (Owner, Manager, Waiter, Cashier, Storeman)
- Two-factor authentication for owners

### API Endpoints

**Authentication:**
- `POST /api/v1/auth/register/` - User registration
- `POST /api/v1/auth/login/` - User login
- `POST /api/v1/auth/logout/` - User logout
- `POST /api/v1/auth/refresh/` - Refresh JWT token

**Orders:**
- `GET /api/v1/orders/` - List orders
- `POST /api/v1/orders/` - Create order
- `GET /api/v1/orders/{id}/` - Get order details
- `POST /api/v1/orders/{id}/payment/` - Process payment
- `POST /api/v1/orders/{id}/void/` - Void order

**Products:**
- `GET /api/v1/products/` - List products
- `POST /api/v1/products/` - Create product
- `GET /api/v1/products/{id}/` - Get product details

**Inventory:**
- `GET /api/v1/inventory/` - Get inventory levels
- `POST /api/v1/inventory/receive/` - Receive stock
- `POST /api/v1/inventory/issue/` - Issue stock to bar
- `POST /api/v1/inventory/request/` - Request stock

**Finance:**
- `POST /api/v1/finance/cash-up/` - Perform cash-up
- `GET /api/v1/finance/cash-ups/` - List cash-ups
- `POST /api/v1/finance/expenses/` - Record expense
- `GET /api/v1/finance/reports/sales/` - Sales report

**Analytics:**
- `GET /api/v1/analytics/waiters/` - Waiter performance
- `GET /api/v1/analytics/bars/` - Bar/till performance
- `GET /api/v1/analytics/products/` - Product analytics
- `GET /api/v1/analytics/dashboard/` - Dashboard data

**Sync:**
- `POST /api/v1/sync/` - Sync offline data

### WebSocket Endpoints

**Dashboard Updates:**
```
ws://localhost:8000/ws/dashboard/
```

**Notifications:**
```
ws://localhost:8000/ws/notifications/
```

### Celery Tasks

- Daily sales report generation
- Low stock alerts
- Automatic backups
- Performance metric calculations
- Suspicious activity detection

## Code Quality

**Run linters:**
```bash
# Black (formatting)
black .

# isort (import sorting)
isort .

# flake8 (linting)
flake8 .

# mypy (type checking)
mypy .
```

## Database Migrations

**Create migrations:**
```bash
python manage.py makemigrations
```

**Run migrations:**
```bash
python manage.py migrate
```

**Show migrations:**
```bash
python manage.py showmigrations
```

## Environment Variables

Key environment variables (see `.env.example`):

- `DEBUG` - Debug mode (True/False)
- `SECRET_KEY` - Django secret key
- `DATABASE_URL` - PostgreSQL connection string
- `REDIS_URL` - Redis connection string
- `ALLOWED_HOSTS` - Comma-separated allowed hosts
- `CORS_ALLOWED_ORIGINS` - Comma-separated CORS origins

## Production Deployment

See the [Deployment Guide](../docs/deployment/) for production deployment instructions.

## Development Workflow

1. Create feature branch
2. Implement changes
3. Write tests
4. Run tests locally
5. Run linters
6. Create pull request
7. Code review
8. Merge to develop/main

## Troubleshooting

**Database connection errors:**
- Verify PostgreSQL is running
- Check `DATABASE_URL` in `.env`
- Ensure database and user exist

**Redis connection errors:**
- Verify Redis is running
- Check `REDIS_URL` in `.env`

**Migration errors:**
- Delete migrations: `find . -path "*/migrations/*.py" -not -name "__init__.py" -delete`
- Reset database: `python manage.py flush`
- Recreate migrations: `python manage.py makemigrations`

## Support

For issues or questions, refer to:
- [SRS Document](../docs/requirements/SRS.md)
- [API Documentation](../docs/api/)
- [Agent Coordination](../AGENT_COORDINATION.md)

## License

Proprietary - All Rights Reserved
