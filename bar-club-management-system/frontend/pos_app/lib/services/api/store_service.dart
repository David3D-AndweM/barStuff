import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';
import '../../models/store.dart';
import 'auth_service.dart';

class StoreService {
  final Dio _dio;
  final AuthService _authService;

  StoreService()
      : _dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl)),
        _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getAccessToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  // Stores CRUD
  Future<Map<String, dynamic>> getStores() async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        AppConfig.storesEndpoint,
        options: Options(headers: headers),
      );

      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to load stores: $e');
    }
  }

  Future<Store> getStore(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.storesEndpoint}$id/',
        options: Options(headers: headers),
      );
      return Store.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load store: $e');
    }
  }

  Future<Store> createStore(Map<String, dynamic> storeData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.storesEndpoint,
        data: storeData,
        options: Options(headers: headers),
      );
      return Store.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create store: $e');
    }
  }

  Future<Store> updateStore(int id, Map<String, dynamic> storeData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.storesEndpoint}$id/',
        data: storeData,
        options: Options(headers: headers),
      );
      return Store.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update store: $e');
    }
  }

  Future<Store> replaceStore(int id, Map<String, dynamic> storeData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.put(
        '${AppConfig.storesEndpoint}$id/',
        data: storeData,
        options: Options(headers: headers),
      );
      return Store.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to replace store: $e');
    }
  }

  Future<void> deleteStore(int id) async {
    try {
      final headers = await _getHeaders();
      await _dio.delete(
        '${AppConfig.storesEndpoint}$id/',
        options: Options(headers: headers),
      );
    } catch (e) {
      throw Exception('Failed to delete store: $e');
    }
  }

  Future<List<BarTill>> getStoreBarsTills(int storeId) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.storesEndpoint}$storeId/bars_tills/',
        options: Options(headers: headers),
      );
      return (response.data as List)
          .map((b) => BarTill.fromJson(b))
          .toList();
    } catch (e) {
      throw Exception('Failed to load store bars/tills: $e');
    }
  }

  // Bars/Tills CRUD
  Future<Map<String, dynamic>> getBarTills({int? storeId}) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{};
      if (storeId != null) queryParams['store'] = storeId;

      final response = await _dio.get(
        AppConfig.barTillsEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to load bars/tills: $e');
    }
  }

  Future<BarTill> getBarTill(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.barTillsEndpoint}$id/',
        options: Options(headers: headers),
      );
      return BarTill.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load bar/till: $e');
    }
  }

  Future<BarTill> createBarTill(Map<String, dynamic> barTillData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.barTillsEndpoint,
        data: barTillData,
        options: Options(headers: headers),
      );
      return BarTill.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create bar/till: $e');
    }
  }

  Future<BarTill> updateBarTill(int id, Map<String, dynamic> barTillData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.barTillsEndpoint}$id/',
        data: barTillData,
        options: Options(headers: headers),
      );
      return BarTill.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update bar/till: $e');
    }
  }

  Future<BarTill> replaceBarTill(int id, Map<String, dynamic> barTillData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.put(
        '${AppConfig.barTillsEndpoint}$id/',
        data: barTillData,
        options: Options(headers: headers),
      );
      return BarTill.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to replace bar/till: $e');
    }
  }

  Future<void> deleteBarTill(int id) async{
    try {
      final headers = await _getHeaders();
      await _dio.delete(
        '${AppConfig.barTillsEndpoint}$id/',
        options: Options(headers: headers),
      );
    } catch (e) {
      throw Exception('Failed to delete bar/till: $e');
    }
  }

  // Get all bar tills (without store filter)
  Future<Map<String, dynamic>> getAllBarTills() async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        AppConfig.barTillsEndpoint,
        options: Options(headers: headers),
      );

      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to load all bars/tills: $e');
    }
  }
}
