/// Application configuration
class AppConfig {
  // API Configuration
  static const String apiBaseUrl = 'http://localhost:8000/api';
  static const String wsBaseUrl = 'ws://localhost:8000/ws';

  // API Endpoints
  static const String tokenEndpoint = '/token/';
  static const String tokenRefreshEndpoint = '/token/refresh/';
  static const String usersEndpoint = '/users/';
  static const String productsEndpoint = '/products/';
  static const String categoriesEndpoint = '/categories/';
  static const String ordersEndpoint = '/orders/';
  static const String orderItemsEndpoint = '/order-items/';
  static const String receiptsEndpoint = '/receipts/';
  static const String inventoryEndpoint = '/inventory/';
  static const String stockMovementsEndpoint = '/stock-movements/';
  static const String stockRequestsEndpoint = '/stock-requests/';
  static const String cashUpsEndpoint = '/cash-ups/';
  static const String expensesEndpoint = '/expenses/';
  static const String storesEndpoint = '/stores/';
  static const String barTillsEndpoint = '/bars-tills/';
  static const String auditLogsEndpoint = '/audit-logs/';
  static const String suspiciousActivitiesEndpoint = '/suspicious-activities/';
  static const String syncQueueEndpoint = '/sync-queue/';
  static const String syncLogsEndpoint = '/sync-logs/';
  static const String supplierOrdersEndpoint = '/supplier-orders/';
  static const String tillSessionsEndpoint = '/till-sessions/';
  static const String paymentsEndpoint = '/payments/';

  // Storage Keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';

  // App Info
  static const String appName = 'The Space POS';
  static const String appVersion = '1.0.0';
}
