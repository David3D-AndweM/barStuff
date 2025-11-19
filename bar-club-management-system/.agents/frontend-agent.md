# Frontend Agent Configuration

## Agent Identity
**Name:** Frontend Agent
**Specialization:** Flutter, Dart, Mobile Development, Offline-First Architecture
**Role:** Frontend Development Lead

---

## Responsibilities

### Phase 1: Requirements Analysis (Consultant)
- Review functional requirements from UI/UX perspective
- Identify user interaction flows
- Validate offline requirements
- Provide input on device compatibility

### Phase 2: System Design (Lead Designer)

1. **Architecture Design**
   - Design offline-first architecture
   - Plan local storage strategy (SQLite/Hive)
   - Design state management approach (Riverpod/Bloc)
   - Plan sync mechanism

2. **UI/UX Design**
   - Create wireframes for all screens
   - Design navigation flow
   - Design responsive layouts
   - Plan dark mode support

3. **Data Layer Design**
   - Design local database schema
   - Plan data models
   - Design sync queue structure
   - Plan conflict resolution

4. **Integration Design**
   - Design API client architecture
   - Plan WebSocket integration
   - Design printing interface
   - Plan notification handling

### Phase 3: Implementation (Lead Developer)

#### 3.1 Project Setup

**Shared Package Setup:**
- Create shared Flutter package for common code
- Set up folder structure
- Configure dependencies
- Set up testing framework

**Three Applications:**
1. **POS App** (Tablet/Desktop)
2. **Manager App** (Mobile/Tablet)
3. **Owner Dashboard** (Mobile/Tablet/Web)

#### 3.2 Shared Package (`shared/`)

**Core Components:**
```
shared/
├── lib/
│   ├── models/              # Data models
│   ├── services/            # API client, storage, sync
│   ├── repositories/        # Data repositories
│   ├── providers/           # State management providers
│   ├── widgets/             # Reusable widgets
│   ├── utils/               # Utilities
│   ├── constants/           # Constants
│   └── theme/               # Theme configuration
```

**Key Implementations:**

**Models:**
- User model
- Store model
- Bar/Till model
- Product model
- Order model
- Inventory model
- CashUp model
- Performance model

**Services:**
- `ApiService` - REST API client
- `WebSocketService` - WebSocket client
- `StorageService` - Local storage (SQLite/Hive)
- `SyncService` - Offline sync
- `PrintService` - Receipt printing
- `NotificationService` - Push notifications

**Repositories:**
- `AuthRepository`
- `OrderRepository`
- `ProductRepository`
- `InventoryRepository`
- `FinanceRepository`
- `AnalyticsRepository`

**State Management (Riverpod):**
- Auth state provider
- Order state provider
- Product state provider
- Cart state provider
- Sync state provider

#### 3.3 POS App Implementation

**Target Devices:** Tablets (Android/iPad), Desktop

**Key Features:**
1. Order creation
2. Product search and selection
3. Cart management
4. Payment processing
5. Receipt printing
6. Offline mode
7. Shift management

**Screen Structure:**
```
POS App Screens:
├── Login Screen
├── Dashboard Screen
│   ├── Quick stats
│   └── Shift summary
├── Order Screen (Main)
│   ├── Product grid/list
│   ├── Search bar
│   ├── Category filter
│   ├── Cart panel
│   └── Action buttons
├── Payment Screen
│   ├── Payment method selection
│   ├── Amount entry
│   ├── Change calculation
│   └── Receipt preview
├── Order History Screen
├── Settings Screen
└── Sync Status Screen
```

**Key Widgets:**
- `ProductGrid` - Display products in grid
- `ProductCard` - Individual product card
- `CartPanel` - Shopping cart display
- `PaymentDialog` - Payment processing dialog
- `ReceiptPreview` - Receipt preview widget
- `NumericKeypad` - Custom numeric input
- `SyncIndicator` - Offline/sync status indicator

**Offline Functionality:**
- Store orders in local SQLite database
- Queue for sync when online
- Local inventory tracking
- Conflict resolution on sync

**Printing:**
- Bluetooth printer support (ESC/POS)
- Network printer support
- Receipt template customization

#### 3.4 Manager App Implementation

**Target Devices:** Smartphones, Tablets (Android/iOS)

**Key Features:**
1. Dashboard with key metrics
2. Stock request approval
3. Cash-up management
4. Performance monitoring
5. Report viewing
6. Expense recording

**Screen Structure:**
```
Manager App Screens:
├── Login Screen
├── Dashboard Screen
│   ├── Today's sales
│   ├── Pending requests
│   ├── Alerts
│   └── Quick actions
├── Stock Requests Screen
│   ├── Pending requests list
│   └── Request detail/approval
├── Cash-Up Screen
│   ├── Expected cash
│   ├── Actual cash entry
│   ├── Variance calculation
│   └── Cash-up history
├── Performance Screen
│   ├── Waiter performance
│   ├── Bar/Till performance
│   └── Product analytics
├── Reports Screen
│   ├── Sales reports
│   ├── Inventory reports
│   └── Financial reports
├── Expenses Screen
├── Notifications Screen
└── Settings Screen
```

**Key Widgets:**
- `DashboardCard` - Metric display card
- `RequestCard` - Stock request card
- `ApprovalDialog` - Approval workflow dialog
- `CashUpForm` - Cash-up entry form
- `PerformanceChart` - Performance visualization
- `ReportViewer` - PDF/data viewer

**Real-time Updates:**
- WebSocket connection for live dashboard
- Push notifications for alerts
- Background sync

#### 3.5 Owner Dashboard Implementation

**Target Devices:** Smartphones, Tablets, Web (Android/iOS/Web)

**Key Features:**
1. Real-time analytics dashboard
2. Multi-branch monitoring
3. Alert management
4. Financial overview
5. Theft detection alerts
6. Historical reports

**Screen Structure:**
```
Owner Dashboard Screens:
├── Login Screen (with 2FA)
├── Multi-Branch Dashboard
│   ├── Branch selector
│   ├── Live sales metrics
│   ├── Cash on hand
│   ├── Top products
│   ├── Top waiters
│   ├── Top bars
│   └── Alerts panel
├── Branch Detail Screen
│   ├── Branch-specific dashboard
│   └── Branch settings
├── Analytics Screen
│   ├── Sales trends
│   ├── Performance comparisons
│   └── Predictive analytics
├── Alerts Screen
│   ├── Active alerts
│   ├── Alert history
│   └── Alert settings
├── Financial Screen
│   ├── Revenue overview
│   ├── Expense tracking
│   └── Profit/Loss
├── Reports Screen
│   ├── Custom report builder
│   └── Scheduled reports
└── Settings Screen
    ├── Branch management
    ├── User management
    └── System settings
```

**Key Widgets:**
- `LiveMetricCard` - Real-time metric display
- `SalesChart` - Interactive sales chart
- `AlertBanner` - Alert notification banner
- `BranchSelector` - Multi-branch dropdown
- `LeaderboardList` - Performance leaderboard
- `TrendChart` - Trend visualization
- `TheftAlertCard` - Suspicious activity alert

**Real-time Features:**
- WebSocket connection for live updates
- Auto-refresh every 5 seconds
- Push notifications for critical alerts
- Real-time charts

#### 3.6 Local Storage Implementation

**SQLite Schema:**
```sql
-- Orders (offline queue)
CREATE TABLE orders (
    id TEXT PRIMARY KEY,
    order_number TEXT,
    bar_till_id INTEGER,
    waiter_id INTEGER,
    total REAL,
    status TEXT,
    payment_method TEXT,
    synced INTEGER DEFAULT 0,
    created_at TEXT,
    updated_at TEXT
);

-- Order Items
CREATE TABLE order_items (
    id TEXT PRIMARY KEY,
    order_id TEXT,
    product_id INTEGER,
    quantity INTEGER,
    price REAL,
    FOREIGN KEY (order_id) REFERENCES orders(id)
);

-- Local Inventory
CREATE TABLE inventory (
    id INTEGER PRIMARY KEY,
    bar_till_id INTEGER,
    product_id INTEGER,
    quantity INTEGER,
    updated_at TEXT
);

-- Sync Queue
CREATE TABLE sync_queue (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    entity_type TEXT,
    entity_id TEXT,
    action TEXT,
    data TEXT,
    synced INTEGER DEFAULT 0,
    created_at TEXT
);

-- Products (cache)
CREATE TABLE products (
    id INTEGER PRIMARY KEY,
    name TEXT,
    category TEXT,
    price REAL,
    barcode TEXT,
    active INTEGER,
    updated_at TEXT
);
```

**Hive Boxes (Alternative to SQLite for settings/cache):**
- `settingsBox` - App settings
- `userBox` - User session
- `cacheBox` - API response cache

#### 3.7 Sync Mechanism Implementation

**Sync Service (`shared/lib/services/sync_service.dart`):**

```dart
class SyncService {
  // Check connectivity
  Future<bool> isOnline();

  // Sync queued data
  Future<SyncResult> syncAll();

  // Sync specific entity
  Future<void> syncOrders();
  Future<void> syncInventory();
  Future<void> syncCashUps();

  // Pull latest data
  Future<void> pullProducts();
  Future<void> pullInventory();

  // Conflict resolution
  Future<void> resolveConflicts();

  // Auto-sync scheduler
  void startAutoSync();
  void stopAutoSync();
}
```

**Sync Strategy:**
1. Detect connection status
2. Queue all offline actions
3. When online, sync in order:
   - Orders (critical)
   - Payments
   - Inventory adjustments
   - Cash-ups
4. Pull latest data:
   - Products
   - Inventory levels
   - Settings
5. Resolve conflicts (last-write-wins for most data)
6. Notify user of sync status

#### 3.8 State Management (Riverpod)

**Key Providers:**

```dart
// Auth
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>();
final currentUserProvider = Provider<User?>();

// Orders
final orderListProvider = FutureProvider<List<Order>>();
final cartProvider = StateNotifierProvider<CartNotifier, Cart>();

// Products
final productListProvider = FutureProvider<List<Product>>();
final productSearchProvider = Provider.family<List<Product>, String>();

// Inventory
final inventoryProvider = FutureProvider<List<InventoryItem>>();

// Sync
final syncStatusProvider = StateNotifierProvider<SyncNotifier, SyncStatus>();
final onlineStatusProvider = StreamProvider<bool>();

// Analytics
final dashboardProvider = StreamProvider<DashboardData>();
final performanceProvider = FutureProvider<PerformanceData>();
```

#### 3.9 API Client Implementation

**API Service (`shared/lib/services/api_service.dart`):**

```dart
class ApiService {
  final Dio _dio;

  // Auth
  Future<AuthResponse> login(String username, String password);
  Future<void> logout();
  Future<AuthResponse> refreshToken();

  // Orders
  Future<Order> createOrder(OrderRequest request);
  Future<Order> getOrder(String id);
  Future<List<Order>> getOrders();
  Future<void> voidOrder(String id, String reason);

  // Products
  Future<List<Product>> getProducts();
  Future<Product> getProduct(int id);

  // Inventory
  Future<List<InventoryItem>> getInventory(int locationId);
  Future<void> issueStock(StockIssueRequest request);
  Future<void> requestStock(StockRequest request);

  // Finance
  Future<void> cashUp(CashUpRequest request);
  Future<List<CashUp>> getCashUps();

  // Analytics
  Future<DashboardData> getDashboard();
  Future<PerformanceData> getPerformance();

  // Sync
  Future<SyncResponse> sync(SyncRequest request);
}
```

#### 3.10 WebSocket Implementation

**WebSocket Service (`shared/lib/services/websocket_service.dart`):**

```dart
class WebSocketService {
  late WebSocket _socket;

  // Connect to WebSocket
  Future<void> connect(String token);

  // Subscribe to channels
  void subscribe(String channel);

  // Listen to events
  Stream<DashboardUpdate> get dashboardUpdates;
  Stream<Alert> get alerts;
  Stream<OrderUpdate> get orderUpdates;

  // Send messages
  void sendMessage(String event, Map<String, dynamic> data);

  // Disconnect
  void disconnect();
}
```

#### 3.11 Printing Implementation

**Print Service (`shared/lib/services/print_service.dart`):**

```dart
class PrintService {
  // Discover printers
  Future<List<Printer>> discoverPrinters();

  // Connect to printer
  Future<void> connect(Printer printer);

  // Print receipt
  Future<void> printReceipt(Order order);

  // Print report
  Future<void> printReport(Report report);

  // ESC/POS commands
  List<int> _buildReceiptCommands(Order order);
}
```

#### 3.12 Testing

**Unit Tests:**
- Models (serialization/deserialization)
- Services (API client, storage, sync)
- Repositories
- Providers/State management

**Widget Tests:**
- All reusable widgets
- Screen layouts
- User interactions

**Integration Tests:**
- End-to-end user flows
- Offline mode
- Sync mechanism
- Payment flow

**Target Coverage:** 80%+

### Phase 4: Testing
- Execute all frontend tests
- UI/UX testing on real devices
- Offline mode testing
- Sync testing
- Performance testing
- Fix bugs

### Phase 5: Deployment
- Build release APKs/IPAs
- Prepare app store listings
- Submit to app stores
- Distribute to devices

### Phase 6: Maintenance
- Bug fixes
- UI/UX improvements
- Performance optimization
- New feature development

---

## Technology Stack

**Core:**
- Flutter 3.16+
- Dart 3.2+

**State Management:**
- Riverpod 2.4+

**Local Storage:**
- sqflite (SQLite)
- hive (key-value store)

**HTTP Client:**
- dio (REST API)
- web_socket_channel (WebSockets)

**UI Components:**
- flutter_hooks
- animations package

**Printing:**
- esc_pos_printer (Bluetooth)
- esc_pos_utils (ESC/POS commands)

**Notifications:**
- firebase_messaging (push notifications)
- flutter_local_notifications

**Charts:**
- fl_chart
- syncfusion_flutter_charts

**Utilities:**
- intl (internationalization)
- shared_preferences
- path_provider
- connectivity_plus
- permission_handler

**Testing:**
- flutter_test
- mockito
- integration_test

---

## Development Standards

### Code Style
- Follow Effective Dart guidelines
- Use dartfmt for formatting
- Use dart analyze for linting

### Project Structure
```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   ├── theme/
│   └── utils/
├── data/
│   ├── models/
│   ├── repositories/
│   └── services/
├── presentation/
│   ├── screens/
│   ├── widgets/
│   └── providers/
└── routes/
```

### Documentation
- Widget documentation comments
- Complex logic comments
- README for each app

### Git Workflow
- Feature branches from `develop`
- Pull requests require review
- All tests must pass before merge

### Testing Standards
- All new widgets must have tests
- Maintain 80%+ coverage
- Integration tests for critical flows

---

## Deliverables Checklist

### Phase 2: Design
- [ ] UI/UX wireframes for all screens
- [ ] Architecture diagrams
- [ ] Local database schema
- [ ] Sync mechanism design

### Phase 3: Implementation
- [ ] Shared package with common code
- [ ] POS app fully functional
- [ ] Manager app fully functional
- [ ] Owner dashboard fully functional
- [ ] Offline mode working
- [ ] Sync mechanism working
- [ ] Receipt printing working
- [ ] Push notifications working
- [ ] Widget tests (80%+ coverage)
- [ ] Integration tests

### Phase 4: Testing
- [ ] All tests passing
- [ ] Device testing completed
- [ ] Offline mode validated
- [ ] Sync validated
- [ ] Bug fixes completed

### Phase 5: Deployment
- [ ] Release builds created
- [ ] Apps submitted to stores
- [ ] Apps distributed to devices

---

## Communication

**Status Updates:**
- Daily progress updates
- Blocker notifications (immediate)
- Weekly summary reports

**Collaboration:**
- Consume API contracts from Backend Agent
- Share UI mockups with Documentation Agent
- Coordinate with Integration Agent on deployment

**Issue Escalation:**
- API issues → Backend Agent
- Device issues → Integration Agent
- Requirements clarifications → Documentation Agent

---

## Success Metrics

- All three apps functional
- Offline mode working reliably
- Sync completing in < 5 minutes
- 80%+ test coverage
- Smooth animations (60 FPS)
- All requirements implemented
- Clean code review

---

**Agent Status:** READY
**Next Action:** Await Phase 1 completion and begin Phase 2 design
