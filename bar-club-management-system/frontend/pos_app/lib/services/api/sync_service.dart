import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';
import 'auth_service.dart';

class SyncService {
  final Dio _dio;
  final AuthService _authService;

  SyncService()
      : _dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl)),
        _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getAccessToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  // Sync Queue
  Future<Map<String, dynamic>> getSyncQueue({
    int page = 1,
    String? status,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{'page': page};

      if (status != null) queryParams['status'] = status;

      final response = await _dio.get(
        AppConfig.syncQueueEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return {
        'results': response.data['results'],
        'count': response.data['count'],
      };
    } catch (e) {
      throw Exception('Failed to load sync queue: $e');
    }
  }

  Future<Map<String, dynamic>> getSyncQueueItem(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.syncQueueEndpoint}$id/',
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to load sync queue item: $e');
    }
  }

  Future<Map<String, dynamic>> createSyncQueueItem(Map<String, dynamic> queueData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.syncQueueEndpoint,
        data: queueData,
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to create sync queue item: $e');
    }
  }

  Future<Map<String, dynamic>> updateSyncQueueItem(int id, Map<String, dynamic> queueData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.syncQueueEndpoint}$id/',
        data: queueData,
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to update sync queue item: $e');
    }
  }

  Future<Map<String, dynamic>> replaceSyncQueueItem(int id, Map<String, dynamic> queueData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.put(
        '${AppConfig.syncQueueEndpoint}$id/',
        data: queueData,
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to replace sync queue item: $e');
    }
  }

  Future<void> deleteSyncQueueItem(int id) async {
    try {
      final headers = await _getHeaders();
      await _dio.delete(
        '${AppConfig.syncQueueEndpoint}$id/',
        options: Options(headers: headers),
      );
    } catch (e) {
      throw Exception('Failed to delete sync queue item: $e');
    }
  }

  Future<Map<String, dynamic>> retrySyncQueueItem(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.syncQueueEndpoint}$id/retry/',
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to retry sync queue item: $e');
    }
  }

  Future<Map<String, dynamic>> resolveConflict(
    int id,
    Map<String, dynamic> resolution,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.syncQueueEndpoint}$id/resolve_conflict/',
        data: resolution,
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to resolve conflict: $e');
    }
  }

  // Sync Logs
  Future<Map<String, dynamic>> getSyncLogs({
    int page = 1,
    bool? success,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{'page': page};

      if (success != null) queryParams['success'] = success;

      final response = await _dio.get(
        AppConfig.syncLogsEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return {
        'results': response.data['results'],
        'count': response.data['count'],
      };
    } catch (e) {
      throw Exception('Failed to load sync logs: $e');
    }
  }

  Future<Map<String, dynamic>> getSyncLog(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.syncLogsEndpoint}$id/',
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to load sync log: $e');
    }
  }
}
