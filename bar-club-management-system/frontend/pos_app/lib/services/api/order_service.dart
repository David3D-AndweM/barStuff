import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';
import '../../models/order.dart';
import 'auth_service.dart';

class OrderService {
  final Dio _dio;
  final AuthService _authService;

  OrderService()
      : _dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl)),
        _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getAccessToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<Map<String, dynamic>> getOrders({
    int page = 1,
    String? status,
    String? orderType,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{
        'page': page,
      };

      if (status != null) queryParams['status'] = status;
      if (orderType != null) queryParams['order_type'] = orderType;

      final response = await _dio.get(
        AppConfig.ordersEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return {
        'results': (response.data['results'] as List)
            .map((o) => Order.fromJson(o))
            .toList(),
        'count': response.data['count'],
        'next': response.data['next'],
        'previous': response.data['previous'],
      };
    } catch (e) {
      throw Exception('Failed to load orders: $e');
    }
  }

  Future<Order> getOrder(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.ordersEndpoint}$id/',
        options: Options(headers: headers),
      );
      return Order.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load order: $e');
    }
  }

  Future<Order> createOrder(Order order) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.ordersEndpoint,
        data: order.toJson(),
        options: Options(headers: headers),
      );
      return Order.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  Future<Order> updateOrderStatus(int id, String status) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.ordersEndpoint}$id/',
        data: {'status': status},
        options: Options(headers: headers),
      );
      return Order.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update order: $e');
    }
  }

  Future<Order> replaceOrder(int id, Map<String, dynamic> orderData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.put(
        '${AppConfig.ordersEndpoint}$id/',
        data: orderData,
        options: Options(headers: headers),
      );
      return Order.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to replace order: $e');
    }
  }

  Future<Order> confirmOrder(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.ordersEndpoint}$id/confirm/',
        options: Options(headers: headers),
      );
      return Order.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to confirm order: $e');
    }
  }

  Future<Order> payOrder(int id, Map<String, dynamic> paymentData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.ordersEndpoint}$id/pay/',
        data: paymentData,
        options: Options(headers: headers),
      );
      return Order.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to pay order: $e');
    }
  }

  Future<Order> voidOrder(int id, String voidReason) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.ordersEndpoint}$id/void/',
        data: {'void_reason': voidReason},
        options: Options(headers: headers),
      );
      return Order.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to void order: $e');
    }
  }
}
