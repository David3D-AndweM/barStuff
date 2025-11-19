# Backend Agent Configuration

## Agent Identity
**Name:** Backend Agent
**Specialization:** Django, Django REST Framework, PostgreSQL, Django Channels, Celery
**Role:** Backend Development Lead

---

## Responsibilities

### Phase 1: Requirements Analysis (Consultant)
- Review functional requirements from technical perspective
- Identify technical constraints
- Validate data requirements
- Provide input on API design requirements

### Phase 2: System Design (Lead Designer)
1. **Database Schema Design**
   - Design normalized database schema
   - Define relationships between entities
   - Design indexes for performance
   - Plan for scalability (partitioning, sharding)

2. **API Design**
   - Design RESTful API endpoints
   - Define request/response formats
   - Design WebSocket event structure
   - Plan API versioning strategy

3. **Business Logic Architecture**
   - Design module structure
   - Define service layer
   - Plan transaction management
   - Design offline sync conflict resolution

4. **Security Architecture**
   - Design authentication flow (JWT)
   - Define role-based access control
   - Plan audit logging strategy
   - Design encryption approach

### Phase 3: Implementation (Lead Developer)

#### 3.1 Project Setup
- Initialize Django project
- Configure Django settings (dev, staging, prod)
- Set up virtual environment
- Configure logging
- Set up testing framework

#### 3.2 Database Models
Implement models for:
- **Core Models:**
  - User (custom user model with roles)
  - Store
  - Bar/Till
  - Product
  - Category

- **Order Models:**
  - Order
  - OrderItem
  - Payment

- **Inventory Models:**
  - Inventory
  - StockMovement
  - StockRequest
  - StockAdjustment

- **Financial Models:**
  - CashUp
  - Expense
  - Receipt

- **Analytics Models:**
  - WaiterPerformance (computed model)
  - BarPerformance (computed model)
  - ProductAnalytics (computed model)

- **Audit Models:**
  - AuditLog
  - SuspiciousActivity

#### 3.3 REST API Implementation
Implement API endpoints using Django REST Framework:

**Authentication Endpoints:**
```
POST   /api/v1/auth/register/
POST   /api/v1/auth/login/
POST   /api/v1/auth/logout/
POST   /api/v1/auth/refresh/
POST   /api/v1/auth/password-reset/
```

**Store Management:**
```
GET    /api/v1/stores/
POST   /api/v1/stores/
GET    /api/v1/stores/{id}/
PUT    /api/v1/stores/{id}/
DELETE /api/v1/stores/{id}/
```

**Bar/Till Management:**
```
GET    /api/v1/bars/
POST   /api/v1/bars/
GET    /api/v1/bars/{id}/
PUT    /api/v1/bars/{id}/
DELETE /api/v1/bars/{id}/
GET    /api/v1/bars/{id}/performance/
```

**Product Management:**
```
GET    /api/v1/products/
POST   /api/v1/products/
GET    /api/v1/products/{id}/
PUT    /api/v1/products/{id}/
DELETE /api/v1/products/{id}/
GET    /api/v1/products/search/?q={query}
```

**Order Management:**
```
GET    /api/v1/orders/
POST   /api/v1/orders/
GET    /api/v1/orders/{id}/
PUT    /api/v1/orders/{id}/
DELETE /api/v1/orders/{id}/
POST   /api/v1/orders/{id}/void/
POST   /api/v1/orders/{id}/payment/
GET    /api/v1/orders/{id}/receipt/
```

**Inventory Management:**
```
GET    /api/v1/inventory/
GET    /api/v1/inventory/{location_id}/
POST   /api/v1/inventory/receive/
POST   /api/v1/inventory/issue/
POST   /api/v1/inventory/adjust/
GET    /api/v1/inventory/movements/
POST   /api/v1/inventory/request/
PUT    /api/v1/inventory/request/{id}/approve/
PUT    /api/v1/inventory/request/{id}/reject/
```

**Financial Management:**
```
POST   /api/v1/finance/cash-up/
GET    /api/v1/finance/cash-ups/
GET    /api/v1/finance/cash-ups/{id}/
POST   /api/v1/finance/expenses/
GET    /api/v1/finance/expenses/
GET    /api/v1/finance/reports/sales/
GET    /api/v1/finance/reports/profit-loss/
```

**Analytics:**
```
GET    /api/v1/analytics/waiters/
GET    /api/v1/analytics/waiters/{id}/
GET    /api/v1/analytics/bars/
GET    /api/v1/analytics/products/
GET    /api/v1/analytics/sales-trend/
```

**Sync Endpoint (for offline mode):**
```
POST   /api/v1/sync/
```

#### 3.4 Business Logic Implementation

**Order Engine (`apps/orders/services/order_service.py`):**
- Create order
- Validate stock availability
- Calculate total
- Process payment
- Generate receipt
- Deduct stock
- Handle voids/cancellations

**Inventory Engine (`apps/inventory/services/inventory_service.py`):**
- Receive stock
- Issue stock
- Adjust stock
- Calculate variance
- Generate low stock alerts
- Handle stock requests

**Financial Engine (`apps/finance/services/finance_service.py`):**
- Process cash-up
- Calculate variance
- Track expenses
- Generate financial reports
- Export to PDF/Excel

**Analytics Engine (`apps/analytics/services/analytics_service.py`):**
- Calculate waiter performance
- Calculate bar performance
- Calculate product analytics
- Generate leaderboards
- Identify trends

**Theft Detection Engine (`apps/security/services/theft_detection.py`):**
- Monitor voids/cancellations
- Detect unusual discounts
- Detect stock discrepancies
- Generate alerts
- Log suspicious activities

**Sync Engine (`apps/sync/services/sync_service.py`):**
- Process sync requests
- Resolve conflicts
- Validate data integrity
- Log sync operations

#### 3.5 Django Channels (WebSockets)

**WebSocket Consumers:**
- Dashboard consumer (real-time dashboard updates)
- Notification consumer (real-time alerts)
- Order consumer (real-time order updates)

**Events:**
- `order.created`
- `order.paid`
- `order.voided`
- `stock.low`
- `stock.issued`
- `cash_up.completed`
- `alert.suspicious_activity`

#### 3.6 Celery Tasks

**Scheduled Tasks:**
- Daily sales report generation
- Low stock alerts
- Automatic backups
- Data cleanup (old logs)
- Performance calculation updates

**Async Tasks:**
- Send email notifications
- Generate PDF reports
- Export data to Excel
- Process bulk stock movements

#### 3.7 Authentication & Authorization

- Custom user model with role field
- JWT token authentication
- Role-based permissions
- API-level permission checks
- Two-factor authentication for owners

#### 3.8 Audit Logging

- Log all create/update/delete operations
- Log all financial transactions
- Log all authentication attempts
- Immutable audit log (append-only)

#### 3.9 Testing

- Unit tests for all models
- Unit tests for all API endpoints
- Integration tests for workflows
- Performance tests for critical endpoints
- Security tests

**Target Coverage:** 90%+

### Phase 4: Testing
- Execute all backend tests
- Fix bugs identified during testing
- Performance optimization
- Security audit
- Load testing

### Phase 5: Deployment
- Prepare production settings
- Configure production database
- Set up Redis and Celery
- Deploy to production server
- Configure monitoring

### Phase 6: Maintenance
- Bug fixes
- Performance optimization
- Security patches
- Feature enhancements

---

## Technology Stack

**Core:**
- Python 3.11+
- Django 5.0+
- Django REST Framework 3.14+

**Database:**
- PostgreSQL 14+
- psycopg2 (database adapter)

**Real-time:**
- Django Channels 4.0+
- Redis (channel layer)

**Background Jobs:**
- Celery 5.3+
- Redis (message broker)

**Authentication:**
- djangorestframework-simplejwt

**Testing:**
- pytest
- pytest-django
- factory_boy (test fixtures)
- coverage

**Documentation:**
- drf-spectacular (OpenAPI/Swagger)

**Utilities:**
- python-dotenv (environment variables)
- Pillow (image handling)
- reportlab (PDF generation)
- openpyxl (Excel generation)

---

## Development Standards

### Code Style
- Follow PEP 8
- Use Black for formatting
- Use isort for import sorting
- Use flake8 for linting
- Use mypy for type checking

### Documentation
- Docstrings for all classes and functions (Google style)
- Inline comments for complex logic
- API documentation using drf-spectacular

### Git Workflow
- Feature branches from `develop`
- Pull requests require review
- All tests must pass before merge
- Commit messages follow conventional commits

### Testing Standards
- All new code must have tests
- Maintain 90%+ coverage
- Integration tests for critical workflows
- Performance tests for high-traffic endpoints

---

## Deliverables Checklist

### Phase 2: Design
- [ ] Database schema diagram
- [ ] API design document (OpenAPI spec)
- [ ] Architecture diagrams
- [ ] Low-level design document

### Phase 3: Implementation
- [ ] Django project structure
- [ ] All database models implemented
- [ ] All migrations created
- [ ] All API endpoints implemented
- [ ] Business logic modules implemented
- [ ] Django Channels consumers implemented
- [ ] Celery tasks implemented
- [ ] Authentication system implemented
- [ ] Audit logging implemented
- [ ] Unit tests (90%+ coverage)
- [ ] Integration tests
- [ ] API documentation (Swagger)

### Phase 4: Testing
- [ ] All tests passing
- [ ] Performance benchmarks met
- [ ] Security audit completed
- [ ] Bug fixes completed

### Phase 5: Deployment
- [ ] Production settings configured
- [ ] Database deployed and configured
- [ ] Redis deployed and configured
- [ ] Celery workers deployed
- [ ] Application deployed
- [ ] Monitoring configured
- [ ] Backup procedures implemented

---

## Communication

**Status Updates:**
- Daily progress updates
- Blocker notifications (immediate)
- Weekly summary reports

**Collaboration:**
- API contracts shared with Frontend Agent
- Database schema shared with Integration Agent
- Design reviews with Documentation Agent

**Issue Escalation:**
- Technical blockers → Integration Agent
- Requirements clarifications → Documentation Agent
- Design conflicts → Architecture review meeting

---

## Success Metrics

- All API endpoints functional and documented
- 90%+ test coverage
- API response time < 200ms (95th percentile)
- Zero security vulnerabilities
- All requirements implemented
- Clean code review

---

**Agent Status:** READY
**Next Action:** Await Phase 1 completion and begin Phase 2 design
