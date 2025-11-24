# Frontend-Backend API Connection Analysis

## ✅ **CONNECTED ENDPOINTS** (Frontend has services)

### 1. **Authentication** ✅
- **Backend**: `/api/token/`, `/api/token/refresh/`
- **Frontend**: `AuthService` ✅
  - `login()` → POST `/api/token/`
  - `getCurrentUser()` → GET `/api/users/me/`
  - Token refresh (not implemented but endpoint exists)

### 2. **Users** ⚠️ PARTIAL
- **Backend**: `/api/users/` (CRUD + custom actions)
  - Custom actions: `/api/users/me/`, `/api/users/{id}/activate/`, `/api/users/{id}/deactivate/`
- **Frontend**: `AuthService` (only `/me/` endpoint)
- **Missing**: Full user management (list, create, update, activate/deactivate)

### 3. **Products** ✅
- **Backend**: `/api/products/` (CRUD)
- **Frontend**: `ProductService` ✅
  - `getProducts()`, `getProduct()`, `createProduct()`, `updateProduct()`, `deleteProduct()`

### 4. **Categories** ✅
- **Backend**: `/api/categories/` (CRUD + `/api/categories/tree/`)
- **Frontend**: `ProductService` ✅
  - `getCategories()`, `getCategory()`
  - **Missing**: `/api/categories/tree/` custom action

### 5. **Orders** ⚠️ PARTIAL
- **Backend**: `/api/orders/` (CRUD + custom actions)
  - Custom actions: `/api/orders/{id}/confirm/`, `/api/orders/{id}/pay/`, `/api/orders/{id}/void/`
- **Frontend**: `OrderService` ⚠️
  - ✅ `getOrders()`, `getOrder()`, `createOrder()`, `updateOrderStatus()`
  - ❌ **MISSING**: `confirm()`, `pay()`, `void()` custom actions
  - ❌ **WRONG**: `cancelOrder()` calls `/api/orders/{id}/cancel/` but backend has `/api/orders/{id}/void/`

### 6. **Order Items** ❌ NOT CONNECTED
- **Backend**: `/api/order-items/` (Read-only)
- **Frontend**: **NO SERVICE** ❌

### 7. **Stores** ✅
- **Backend**: `/api/stores/` (CRUD + `/api/stores/{id}/bars_tills/`)
- **Frontend**: `StoreService` ✅
  - `getStores()`
  - **Missing**: `/api/stores/{id}/bars_tills/` custom action (but has `getBarTills()` with query param)

### 8. **Bars/Tills** ✅
- **Backend**: `/api/bars-tills/` (CRUD)
- **Frontend**: `StoreService` ✅
  - `getBarTills()`

### 9. **Inventory** ⚠️ PARTIAL
- **Backend**: `/api/inventory/` (CRUD + `/api/inventory/low_stock/`)
- **Frontend**: `InventoryService` ⚠️
  - ✅ `getInventory()` (with low_stock query param)
  - ❌ **MISSING**: `/api/inventory/low_stock/` custom action endpoint

### 10. **Stock Movements** ✅
- **Backend**: `/api/stock-movements/` (CRUD)
- **Frontend**: `InventoryService` ✅
  - `getStockMovements()`, `createStockMovement()`

### 11. **Stock Requests** ⚠️ PARTIAL
- **Backend**: `/api/stock-requests/` (CRUD + custom actions)
  - Custom actions: `/api/stock-requests/{id}/approve/`, `/api/stock-requests/{id}/reject/`, `/api/stock-requests/{id}/fulfill/`
- **Frontend**: `InventoryService` ⚠️
  - ✅ `getStockRequests()`, `createStockRequest()`, `updateStockRequestStatus()`
  - ❌ **MISSING**: Specific `approve()`, `reject()`, `fulfill()` methods (uses generic `updateStockRequestStatus()`)

### 12. **Cash Ups** ✅
- **Backend**: `/api/cash-ups/` (CRUD)
- **Frontend**: `FinanceService` ✅
  - `getCashUps()`, `createCashUp()`

### 13. **Expenses** ⚠️ PARTIAL
- **Backend**: `/api/expenses/` (CRUD + `/api/expenses/{id}/approve/`)
- **Frontend**: `FinanceService` ⚠️
  - ✅ `getExpenses()`, `createExpense()`, `updateExpenseStatus()`
  - ❌ **MISSING**: `/api/expenses/{id}/approve/` custom action (uses generic update)

### 14. **Receipts** ❌ NOT CONNECTED
- **Backend**: `/api/receipts/` (CRUD + `/api/receipts/{id}/print_receipt/`)
- **Frontend**: **NO SERVICE** ❌

---

## ❌ **MISSING FRONTEND SERVICES** (Backend has endpoints)

### 1. **Order Items Service** ❌
- **Backend**: `/api/order-items/` (Read-only ViewSet)
- **Frontend**: No service exists
- **Impact**: Cannot fetch order items separately

### 2. **Receipts Service** ❌
- **Backend**: `/api/receipts/` + `/api/receipts/{id}/print_receipt/`
- **Frontend**: No service exists
- **Impact**: Cannot manage receipts or print them

### 3. **Security Service** ❌
- **Backend**: 
  - `/api/audit-logs/` (Read-only)
  - `/api/suspicious-activities/` + custom actions:
    - `/api/suspicious-activities/{id}/investigate/`
    - `/api/suspicious-activities/{id}/resolve/`
    - `/api/suspicious-activities/{id}/mark_false_positive/`
- **Frontend**: No service exists
- **Impact**: Cannot view audit logs or manage suspicious activities

### 4. **Sync Service** ❌
- **Backend**: 
  - `/api/sync-queue/` + custom actions:
    - `/api/sync-queue/{id}/retry/`
    - `/api/sync-queue/{id}/resolve_conflict/`
  - `/api/sync-logs/` (Read-only)
- **Frontend**: No service exists
- **Impact**: Cannot manage offline sync queue or view sync logs

---

## ⚠️ **INCORRECT CONNECTIONS**

### 1. **Order Cancel Endpoint** ❌
- **Frontend**: `OrderService.cancelOrder()` calls `/api/orders/{id}/cancel/`
- **Backend**: Has `/api/orders/{id}/void/` (not `cancel/`)
- **Fix**: Change to `/api/orders/{id}/void/` and send `void_reason` in request body

### 2. **Categories Endpoint Path** ⚠️
- **Frontend**: Uses string replacement: `AppConfig.productsEndpoint.replaceAll('products', 'categories')`
- **Backend**: `/api/categories/`
- **Issue**: Fragile - if endpoint path changes, this breaks
- **Fix**: Add `categoriesEndpoint` constant (already exists in AppConfig but not used correctly)

---

## 📊 **SUMMARY STATISTICS**

### Backend Endpoints: **18 ViewSets**
1. ✅ Fully Connected: **8** (44%)
2. ⚠️ Partially Connected: **5** (28%)
3. ❌ Not Connected: **5** (28%)

### Custom Actions: **19 total**
1. ✅ Used: **0** (0%)
2. ⚠️ Partially Used (via generic methods): **~5** (26%)
3. ❌ Not Used: **14** (74%)

---

## 🔧 **RECOMMENDED FIXES**

### High Priority
1. **Fix Order Cancel/Void**: Change `cancelOrder()` to use `/void/` endpoint
2. **Add Receipts Service**: Critical for POS functionality
3. **Add Order Items Service**: Needed for order details
4. **Fix Categories Endpoint**: Use proper constant instead of string replacement

### Medium Priority
5. **Add Order Custom Actions**: `confirm()`, `pay()`, `void()` methods
6. **Add Stock Request Custom Actions**: `approve()`, `reject()`, `fulfill()` methods
7. **Add Expense Approve Action**: Use `/approve/` endpoint
8. **Add Inventory Low Stock Action**: Use `/low_stock/` endpoint
9. **Add Categories Tree Action**: Use `/tree/` endpoint

### Low Priority (Admin/Manager Features)
10. **Add Security Service**: For audit logs and suspicious activities
11. **Add Sync Service**: For offline sync management
12. **Add User Management**: Full CRUD + activate/deactivate

---

## ✅ **CORRECTLY CONFIGURED**

- Base URL: `http://localhost:8000/api` ✅
- WebSocket URL: `ws://localhost:8000/ws` ✅
- Authentication: JWT Bearer tokens ✅
- Headers: Authorization and Content-Type ✅

