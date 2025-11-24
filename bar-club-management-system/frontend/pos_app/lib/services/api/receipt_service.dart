import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';
import '../../models/receipt.dart';
import 'auth_service.dart';

class ReceiptService {
  final Dio _dio;
  final AuthService _authService;

  ReceiptService()
      : _dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl)),
        _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getAccessToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<Map<String, dynamic>> getReceipts({
    int page = 1,
    int? orderId,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{'page': page};
      if (orderId != null) queryParams['order'] = orderId;

      final response = await _dio.get(
        AppConfig.receiptsEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return {
        'results': (response.data['results'] as List)
            .map((r) => Receipt.fromJson(r))
            .toList(),
        'count': response.data['count'],
      };
    } catch (e) {
      throw Exception('Failed to load receipts: $e');
    }
  }

  Future<Receipt> getReceipt(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.receiptsEndpoint}$id/',
        options: Options(headers: headers),
      );
      return Receipt.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load receipt: $e');
    }
  }

  Future<Receipt> createReceipt(Receipt receipt) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.receiptsEndpoint,
        data: receipt.toJson(),
        options: Options(headers: headers),
      );
      return Receipt.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create receipt: $e');
    }
  }

  Future<Receipt> updateReceipt(int id, Map<String, dynamic> receiptData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.receiptsEndpoint}$id/',
        data: receiptData,
        options: Options(headers: headers),
      );
      return Receipt.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update receipt: $e');
    }
  }

  Future<Receipt> replaceReceipt(int id, Map<String, dynamic> receiptData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.put(
        '${AppConfig.receiptsEndpoint}$id/',
        data: receiptData,
        options: Options(headers: headers),
      );
      return Receipt.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to replace receipt: $e');
    }
  }

  Future<void> deleteReceipt(int id) async {
    try {
      final headers = await _getHeaders();
      await _dio.delete(
        '${AppConfig.receiptsEndpoint}$id/',
        options: Options(headers: headers),
      );
    } catch (e) {
      throw Exception('Failed to delete receipt: $e');
    }
  }

  Future<Map<String, dynamic>> printReceipt(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.receiptsEndpoint}$id/print_receipt/',
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to print receipt: $e');
    }
  }
}
