import 'package:flutter/foundation.dart';
import '../models/inventory.dart';
import '../services/api/inventory_service.dart';

class InventoryProvider with ChangeNotifier {
  final InventoryService _service = InventoryService();

  List<Inventory> _items = [];
  List<StockRequest> _requests = [];
  bool _isLoading = false;
  String? _error;

  List<Inventory> get items => _items;
  List<Inventory> get lowStockItems =>
      _items.where((item) => item.isLowStock).toList();
  List<StockRequest> get requests => _requests;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadInventory({bool lowStockOnly = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.getInventory(lowStockOnly: lowStockOnly);
      _items = ((result['results'] ?? []) as List)
          .map((json) => Inventory.fromJson(json as Map<String, dynamic>))
          .toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadStockRequests({String? status}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _requests = await _service.getStockRequests(status: status);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createStockMovement(StockMovement movement) async {
    try {
      await _service.createStockMovement(movement);
      await loadInventory();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> createStockRequest(StockRequest request) async {
    try {
      await _service.createStockRequest(request);
      await loadStockRequests();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
