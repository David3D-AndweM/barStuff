import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';
import '../../models/inventory.dart';
import 'auth_service.dart';

class InventoryService {
  final Dio _dio;
  final AuthService _authService;

  InventoryService()
      : _dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl)),
        _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getAccessToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<Map<String, dynamic>> getInventory({
    int page = 1,
    bool? lowStockOnly,
    int? storeId,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{'page': page};

      if (lowStockOnly == true) queryParams['low_stock'] = true;
      if (storeId != null) queryParams['store'] = storeId;

      final response = await _dio.get(
        AppConfig.inventoryEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return {
        'results': (response.data['results'] as List)
            .map((i) => Inventory.fromJson(i))
            .toList(),
        'count': response.data['count'],
      };
    } catch (e) {
      throw Exception('Failed to load inventory: $e');
    }
  }

  Future<Inventory> getInventoryItem(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.inventoryEndpoint}$id/',
        options: Options(headers: headers),
      );
      return Inventory.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load inventory item: $e');
    }
  }

  Future<Inventory> createInventoryItem(Map<String, dynamic> inventoryData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.inventoryEndpoint,
        data: inventoryData,
        options: Options(headers: headers),
      );
      return Inventory.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create inventory item: $e');
    }
  }

  Future<Inventory> updateInventoryItem(int id, Map<String, dynamic> inventoryData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.inventoryEndpoint}$id/',
        data: inventoryData,
        options: Options(headers: headers),
      );
      return Inventory.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update inventory item: $e');
    }
  }

  Future<Inventory> replaceInventoryItem(int id, Map<String, dynamic> inventoryData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.put(
        '${AppConfig.inventoryEndpoint}$id/',
        data: inventoryData,
        options: Options(headers: headers),
      );
      return Inventory.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to replace inventory item: $e');
    }
  }

  Future<void> deleteInventoryItem(int id) async {
    try {
      final headers = await _getHeaders();
      await _dio.delete(
        '${AppConfig.inventoryEndpoint}$id/',
        options: Options(headers: headers),
      );
    } catch (e) {
      throw Exception('Failed to delete inventory item: $e');
    }
  }

  Future<List<StockMovement>> getStockMovements({
    int? inventoryId,
    int page = 1,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{'page': page};
      if (inventoryId != null) queryParams['inventory'] = inventoryId;

      final response = await _dio.get(
        AppConfig.stockMovementsEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return (response.data['results'] as List)
          .map((m) => StockMovement.fromJson(m))
          .toList();
    } catch (e) {
      throw Exception('Failed to load stock movements: $e');
    }
  }

  Future<StockMovement> createStockMovement(StockMovement movement) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.stockMovementsEndpoint,
        data: movement.toJson(),
        options: Options(headers: headers),
      );
      return StockMovement.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create stock movement: $e');
    }
  }

  Future<StockMovement> getStockMovement(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.stockMovementsEndpoint}$id/',
        options: Options(headers: headers),
      );
      return StockMovement.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load stock movement: $e');
    }
  }

  Future<StockMovement> updateStockMovement(int id, Map<String, dynamic> movementData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.stockMovementsEndpoint}$id/',
        data: movementData,
        options: Options(headers: headers),
      );
      return StockMovement.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update stock movement: $e');
    }
  }

  Future<void> deleteStockMovement(int id) async {
    try {
      final headers = await _getHeaders();
      await _dio.delete(
        '${AppConfig.stockMovementsEndpoint}$id/',
        options: Options(headers: headers),
      );
    } catch (e) {
      throw Exception('Failed to delete stock movement: $e');
    }
  }

  Future<List<StockRequest>> getStockRequests({
    String? status,
    int page = 1,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{'page': page};
      if (status != null) queryParams['status'] = status;

      final response = await _dio.get(
        AppConfig.stockRequestsEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return (response.data['results'] as List)
          .map((r) => StockRequest.fromJson(r))
          .toList();
    } catch (e) {
      throw Exception('Failed to load stock requests: $e');
    }
  }

  Future<StockRequest> createStockRequest(StockRequest request) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.stockRequestsEndpoint,
        data: request.toJson(),
        options: Options(headers: headers),
      );
      return StockRequest.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create stock request: $e');
    }
  }

  Future<StockRequest> updateStockRequestStatus(
    int id,
    String status,
    double? approvedQuantity,
  ) async {
    try {
      final headers = await _getHeaders();
      final data = <String, dynamic>{'status': status};
      if (approvedQuantity != null) {
        data['approved_quantity'] = approvedQuantity.toString();
      }

      final response = await _dio.patch(
        '${AppConfig.stockRequestsEndpoint}$id/',
        data: data,
        options: Options(headers: headers),
      );
      return StockRequest.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update stock request: $e');
    }
  }

  // Custom actions
  Future<List<Inventory>> getLowStockItems() async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.inventoryEndpoint}low_stock/',
        options: Options(headers: headers),
      );

      return (response.data as List)
          .map((i) => Inventory.fromJson(i))
          .toList();
    } catch (e) {
      throw Exception('Failed to load low stock items: $e');
    }
  }

  Future<StockRequest> approveStockRequest(int id, double quantityApproved) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.stockRequestsEndpoint}$id/approve/',
        data: {'quantity_approved': quantityApproved.toString()},
        options: Options(headers: headers),
      );
      return StockRequest.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to approve stock request: $e');
    }
  }

  Future<StockRequest> rejectStockRequest(int id, String rejectionReason) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.stockRequestsEndpoint}$id/reject/',
        data: {'rejection_reason': rejectionReason},
        options: Options(headers: headers),
      );
      return StockRequest.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to reject stock request: $e');
    }
  }

  Future<StockRequest> fulfillStockRequest(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.stockRequestsEndpoint}$id/fulfill/',
        options: Options(headers: headers),
      );
      return StockRequest.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fulfill stock request: $e');
    }
  }

  // Supplier Orders
  Future<Map<String, dynamic>> getSupplierOrders({String? status, int page = 1}) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{'page': page};
      if (status != null) queryParams['status'] = status;

      final response = await _dio.get(
        AppConfig.supplierOrdersEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to load supplier orders: $e');
    }
  }

  Future<SupplierOrder> createSupplierOrder(Map<String, dynamic> orderData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.supplierOrdersEndpoint,
        data: orderData,
        options: Options(headers: headers),
      );
      return SupplierOrder.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create supplier order: $e');
    }
  }

  Future<SupplierOrder> updateSupplierOrder(int id, Map<String, dynamic> orderData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.supplierOrdersEndpoint}$id/',
        data: orderData,
        options: Options(headers: headers),
      );
      return SupplierOrder.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update supplier order: $e');
    }
  }

  Future<Inventory> updateInventory(int id, Map<String, dynamic> inventoryData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.inventoryEndpoint}$id/',
        data: inventoryData,
        options: Options(headers: headers),
      );
      return Inventory.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update inventory: $e');
    }
  }
}
