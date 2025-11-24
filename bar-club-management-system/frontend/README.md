# Frontend - Bar/Club Management System

Flutter applications for the Bar/Club Management System.

## Applications

This project consists of three Flutter applications:

1. **POS App** - Point of Sale tablet application for waiters and cashiers
2. **Manager App** - Mobile application for managers
3. **Owner Dashboard** - Mobile/web application for owners

All three apps share common code through the `shared` package.

## Technology Stack

- **Framework:** Flutter 3.16+
- **Language:** Dart 3.2+
- **State Management:** Riverpod 2.4+
- **Local Storage:** sqflite (SQLite) + Hive
- **HTTP Client:** Dio
- **WebSockets:** web_socket_channel
- **Charts:** fl_chart
- **Printing:** esc_pos_printer

## Project Structure

```
frontend/
├── shared/                 # Shared package (common code)
│   ├── lib/
│   │   ├── models/        # Data models
│   │   ├── services/      # API, storage, sync services
│   │   ├── repositories/  # Data repositories
│   │   ├── providers/     # Riverpod providers
│   │   ├── widgets/       # Reusable widgets
│   │   ├── utils/         # Utilities
│   │   ├── constants/     # Constants
│   │   └── theme/         # Theme configuration
│   └── pubspec.yaml
├── pos_app/               # POS application
│   ├── lib/
│   │   ├── screens/       # App screens
│   │   ├── widgets/       # App-specific widgets
│   │   └── main.dart
│   └── pubspec.yaml
├── manager_app/           # Manager application
│   ├── lib/
│   │   ├── screens/
│   │   ├── widgets/
│   │   └── main.dart
│   └── pubspec.yaml
├── owner_app/             # Owner Dashboard application
│   ├── lib/
│   │   ├── screens/
│   │   ├── widgets/
│   │   └── main.dart
│   └── pubspec.yaml
└── README.md              # This file
```

## Prerequisites

- Flutter SDK 3.16+
- Dart SDK 3.2+
- Android Studio / Xcode (for mobile deployment)
- VS Code with Flutter extension (recommended)

## Setup Instructions

### 1. Install Flutter

Follow the official Flutter installation guide:
https://docs.flutter.dev/get-started/install

Verify installation:
```bash
flutter doctor
```

### 2. Clone and Setup

```bash
cd bar-club-management-system/frontend
```

### 3. Shared Package Setup

```bash
cd shared
flutter pub get
```

### 4. POS App Setup

```bash
cd ../pos_app
flutter pub get
flutter run
```

### 5. Manager App Setup

```bash
cd ../manager_app
flutter pub get
flutter run
```

### 6. Owner App Setup

```bash
cd ../owner_app
flutter pub get
flutter run
```

## Running Applications

### POS App (Tablet)

**Development:**
```bash
cd pos_app
flutter run
```

**Release Build (Android):**
```bash
flutter build apk --release
```

**Release Build (iOS):**
```bash
flutter build ios --release
```

### Manager App (Mobile)

```bash
cd manager_app
flutter run -d <device_id>
```

### Owner App (Mobile/Web)

**Mobile:**
```bash
cd owner_app
flutter run -d <device_id>
```

**Web:**
```bash
flutter run -d chrome
```

## Configuration

### API Endpoint

Configure the backend API endpoint in each app:

**POS App:** `pos_app/lib/config/api_config.dart`
**Manager App:** `manager_app/lib/config/api_config.dart`
**Owner App:** `owner_app/lib/config/api_config.dart`

```dart
class ApiConfig {
  static const String baseUrl = 'http://localhost:8000/api/v1';
  static const String wsUrl = 'ws://localhost:8000/ws';
}
```

### Environment-Specific Builds

Use flavors for different environments (dev, staging, prod):

```bash
flutter run --flavor dev
flutter run --flavor staging
flutter run --flavor production
```

## Testing

### Run All Tests

**Shared Package:**
```bash
cd shared
flutter test
```

**POS App:**
```bash
cd pos_app
flutter test
```

**Manager App:**
```bash
cd manager_app
flutter test
```

**Owner App:**
```bash
cd owner_app
flutter test
```

### Run Tests with Coverage

```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

### Widget Tests

```bash
flutter test test/widgets/
```

### Integration Tests

```bash
flutter test integration_test/
```

## Key Features

### Shared Package

The shared package provides:
- **Models:** User, Store, Product, Order, Inventory, etc.
- **Services:**
  - `ApiService` - REST API client
  - `WebSocketService` - WebSocket client
  - `StorageService` - Local SQLite storage
  - `SyncService` - Offline sync mechanism
  - `PrintService` - Receipt printing
  - `NotificationService` - Push notifications
- **Repositories:** Data access layer
- **Providers:** Riverpod state management
- **Widgets:** Reusable UI components

### POS App Features

- ✅ Order creation (waiter-assisted)
- ✅ Direct bar/till orders
- ✅ Product selection with search
- ✅ Cart management
- ✅ Payment processing (cash, mobile money)
- ✅ Receipt printing (thermal printer)
- ✅ Offline mode with automatic sync
- ✅ Shift management
- ✅ Order history

### Manager App Features

- ✅ Dashboard with key metrics
- ✅ Stock request approval
- ✅ Cash-up management
- ✅ Performance monitoring (waiters, bars)
- ✅ Report viewing (PDF/Excel)
- ✅ Expense recording
- ✅ Inventory management
- ✅ Push notifications for alerts

### Owner Dashboard Features

- ✅ Real-time multi-branch dashboard
- ✅ Live sales metrics (WebSocket)
- ✅ Top-performing waiters
- ✅ Top-performing bars/tills
- ✅ Best-selling products
- ✅ Financial overview
- ✅ Theft detection alerts
- ✅ Historical reports
- ✅ Branch management
- ✅ User management

## Offline Mode

All apps support offline operation:

### How It Works

1. **Offline Detection:** App detects loss of internet connection
2. **Local Storage:** Orders and actions stored in SQLite
3. **Queue System:** Actions queued for sync
4. **Auto-Sync:** When connection restored, data automatically syncs
5. **Conflict Resolution:** Last-write-wins strategy for most data

### Local Database Schema

```sql
-- Orders (offline queue)
CREATE TABLE orders (
    id TEXT PRIMARY KEY,
    order_number TEXT,
    bar_till_id INTEGER,
    waiter_id INTEGER,
    total REAL,
    status TEXT,
    synced INTEGER DEFAULT 0,
    created_at TEXT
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
```

## State Management

Using Riverpod for state management:

```dart
// Auth provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

// Current user
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});

// Products
final productListProvider = FutureProvider<List<Product>>((ref) async {
  final apiService = ref.watch(apiServiceProvider);
  return await apiService.getProducts();
});

// Cart
final cartProvider = StateNotifierProvider<CartNotifier, Cart>((ref) {
  return CartNotifier();
});
```

## Printing

### Thermal Printer Setup

**Bluetooth Printer:**
```dart
final printer = await BluetoothPrinter.scan();
await printer.connect();
await PrintService.printReceipt(order, printer);
```

**Network Printer:**
```dart
final printer = NetworkPrinter('192.168.1.100', 9100);
await PrintService.printReceipt(order, printer);
```

### Receipt Template

Receipts include:
- Store name and address
- Order number
- Date and time
- Items and quantities
- Subtotal, tax, total
- Payment method
- Waiter name (if applicable)
- QR code (optional)

## WebSocket Integration

### Connect to WebSocket

```dart
final wsService = WebSocketService(
  url: 'ws://localhost:8000/ws/dashboard/',
  token: authToken,
);

await wsService.connect();

// Listen to events
wsService.dashboardUpdates.listen((update) {
  // Update UI with real-time data
});
```

### WebSocket Events

- `order.created` - New order placed
- `order.paid` - Order payment completed
- `stock.low` - Low stock alert
- `cash_up.completed` - Cash-up completed
- `alert.suspicious_activity` - Theft detection alert

## Code Quality

### Formatting

```bash
dart format .
```

### Linting

```bash
dart analyze
```

### Fix Issues

```bash
dart fix --apply
```

## Build & Release

### Android

**Debug APK:**
```bash
flutter build apk --debug
```

**Release APK:**
```bash
flutter build apk --release
```

**App Bundle (for Play Store):**
```bash
flutter build appbundle --release
```

### iOS

**Debug:**
```bash
flutter build ios --debug
```

**Release:**
```bash
flutter build ios --release
```

**Archive for App Store:**
```bash
flutter build ipa
```

### Web

```bash
flutter build web --release
```

## Deployment

### Google Play Store

1. Build app bundle: `flutter build appbundle --release`
2. Sign with release keystore
3. Upload to Google Play Console
4. Complete store listing
5. Submit for review

### Apple App Store

1. Build IPA: `flutter build ipa`
2. Open Xcode and archive
3. Upload to App Store Connect
4. Complete app information
5. Submit for review

### Web Hosting

1. Build: `flutter build web --release`
2. Deploy `build/web/` to hosting (Firebase, Netlify, etc.)

## Troubleshooting

### Common Issues

**Issue: Pod install fails (iOS)**
```bash
cd ios
pod deintegrate
pod install
```

**Issue: Gradle build fails (Android)**
```bash
cd android
./gradlew clean
flutter clean
flutter pub get
```

**Issue: Hot reload not working**
```bash
flutter clean
flutter pub get
flutter run
```

### Performance Optimization

- Use `const` constructors where possible
- Implement `AutoDispose` for providers
- Use `ListView.builder` for large lists
- Lazy-load images
- Minimize rebuilds with `ConsumerWidget`

## Development Workflow

1. Create feature branch
2. Implement UI/feature
3. Write widget tests
4. Test on physical device
5. Run linter and formatter
6. Create pull request
7. Code review
8. Merge to develop

## Dependencies

### Core Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  riverpod: ^2.4.0
  flutter_riverpod: ^2.4.0
  dio: ^5.4.0
  sqflite: ^2.3.0
  hive: ^2.2.3
  web_socket_channel: ^2.4.0
  fl_chart: ^0.66.0
  esc_pos_printer: ^4.1.0
  firebase_messaging: ^14.7.0
  flutter_local_notifications: ^16.3.0
```

### Dev Dependencies

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  mockito: ^5.4.4
  integration_test:
    sdk: flutter
```

## Resources

- [Flutter Documentation](https://docs.flutter.dev)
- [Riverpod Documentation](https://riverpod.dev)
- [Dio Documentation](https://pub.dev/packages/dio)
- [SQLite Tutorial](https://www.sqlitetutorial.net)

## Support

For issues or questions, refer to:
- [SRS Document](../docs/requirements/SRS.md)
- [Frontend Agent Guide](../.agents/frontend-agent.md)
- [Agent Coordination](../AGENT_COORDINATION.md)

## License

Proprietary - All Rights Reserved
