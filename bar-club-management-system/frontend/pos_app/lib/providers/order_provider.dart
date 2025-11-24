import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../services/api/order_service.dart';

class OrderProvider with ChangeNotifier {
  final OrderService _orderService = OrderService();

  List<Order> _orders = [];
  bool _isLoading = false;
  String? _error;
  int _totalCount = 0;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalCount => _totalCount;

  Future<void> loadOrders({
    int page = 1,
    String? status,
    String? orderType,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _orderService.getOrders(
        page: page,
        status: status,
        orderType: orderType,
      );

      _orders = ((result['results'] ?? []) as List)
          .map((json) => Order.fromJson(json as Map<String, dynamic>))
          .toList();
      _totalCount = result['count'] as int? ?? 0;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load orders: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Order?> getOrder(int id) async {
    try {
      return await _orderService.getOrder(id);
    } catch (e) {
      _error = 'Failed to load order: $e';
      notifyListeners();
      return null;
    }
  }

  Future<Order?> createOrder(Order order) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final createdOrder = await _orderService.createOrder(order);
      _orders.insert(0, createdOrder);
      _isLoading = false;
      notifyListeners();
      return createdOrder;
    } catch (e) {
      _error = 'Failed to create order: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateOrderStatus(int id, String status) async {
    try {
      final updatedOrder = await _orderService.updateOrderStatus(id, status);
      final index = _orders.indexWhere((o) => o.id == id);
      if (index >= 0) {
        _orders[index] = updatedOrder;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = 'Failed to update order: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelOrder(int id) async {
    try {
      await _orderService.voidOrder(id, 'Order cancelled by user');
      await loadOrders();
      return true;
    } catch (e) {
      _error = 'Failed to cancel order: $e';
      notifyListeners();
      return false;
    }
  }
}
