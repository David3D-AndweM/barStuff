import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';
import 'auth_service.dart';

class SecurityService {
  final Dio _dio;
  final AuthService _authService;

  SecurityService()
      : _dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl)),
        _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getAccessToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  // Audit Logs
  Future<Map<String, dynamic>> getAuditLogs({
    int page = 1,
    String? action,
    int? userId,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{'page': page};

      if (action != null) queryParams['action'] = action;
      if (userId != null) queryParams['user'] = userId;

      final response = await _dio.get(
        AppConfig.auditLogsEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return {
        'results': response.data['results'],
        'count': response.data['count'],
      };
    } catch (e) {
      throw Exception('Failed to load audit logs: $e');
    }
  }

  Future<Map<String, dynamic>> getAuditLog(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.auditLogsEndpoint}$id/',
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to load audit log: $e');
    }
  }

  // Suspicious Activities
  Future<Map<String, dynamic>> getSuspiciousActivities({
    int page = 1,
    String? status,
    String? activityType,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{'page': page};

      if (status != null) queryParams['status'] = status;
      if (activityType != null) queryParams['activity_type'] = activityType;

      final response = await _dio.get(
        AppConfig.suspiciousActivitiesEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return {
        'results': response.data['results'],
        'count': response.data['count'],
      };
    } catch (e) {
      throw Exception('Failed to load suspicious activities: $e');
    }
  }

  Future<Map<String, dynamic>> getSuspiciousActivity(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.suspiciousActivitiesEndpoint}$id/',
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to load suspicious activity: $e');
    }
  }

  Future<Map<String, dynamic>> createSuspiciousActivity(Map<String, dynamic> activityData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.suspiciousActivitiesEndpoint,
        data: activityData,
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to create suspicious activity: $e');
    }
  }

  Future<Map<String, dynamic>> updateSuspiciousActivity(int id, Map<String, dynamic> activityData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.suspiciousActivitiesEndpoint}$id/',
        data: activityData,
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to update suspicious activity: $e');
    }
  }

  Future<Map<String, dynamic>> replaceSuspiciousActivity(int id, Map<String, dynamic> activityData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.put(
        '${AppConfig.suspiciousActivitiesEndpoint}$id/',
        data: activityData,
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to replace suspicious activity: $e');
    }
  }

  Future<void> deleteSuspiciousActivity(int id) async {
    try {
      final headers = await _getHeaders();
      await _dio.delete(
        '${AppConfig.suspiciousActivitiesEndpoint}$id/',
        options: Options(headers: headers),
      );
    } catch (e) {
      throw Exception('Failed to delete suspicious activity: $e');
    }
  }

  Future<Map<String, dynamic>> investigateSuspiciousActivity(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.suspiciousActivitiesEndpoint}$id/investigate/',
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to investigate suspicious activity: $e');
    }
  }

  Future<Map<String, dynamic>> resolveSuspiciousActivity(
    int id,
    Map<String, dynamic> resolutionData,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.suspiciousActivitiesEndpoint}$id/resolve/',
        data: resolutionData,
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to resolve suspicious activity: $e');
    }
  }

  Future<Map<String, dynamic>> markFalsePositive(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.suspiciousActivitiesEndpoint}$id/mark_false_positive/',
        options: Options(headers: headers),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to mark as false positive: $e');
    }
  }
}
