import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';
import '../../models/order_item.dart';
import 'auth_service.dart';

class OrderItemService {
  final Dio _dio;
  final AuthService _authService;

  OrderItemService()
      : _dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl)),
        _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getAccessToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<Map<String, dynamic>> getOrderItems({
    int page = 1,
    int? orderId,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{'page': page};
      if (orderId != null) queryParams['order'] = orderId;

      final response = await _dio.get(
        AppConfig.orderItemsEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return {
        'results': (response.data['results'] as List)
            .map((item) => OrderItem.fromJson(item))
            .toList(),
        'count': response.data['count'],
      };
    } catch (e) {
      throw Exception('Failed to load order items: $e');
    }
  }

  Future<OrderItem> getOrderItem(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.orderItemsEndpoint}$id/',
        options: Options(headers: headers),
      );
      return OrderItem.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load order item: $e');
    }
  }
}
