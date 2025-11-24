import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';
import '../../models/user.dart';
import 'auth_service.dart';

class UserService {
  final Dio _dio;
  final AuthService _authService;

  UserService()
      : _dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl)),
        _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getAccessToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<Map<String, dynamic>> getUsers({
    int page = 1,
    String? role,
    bool? isActive,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{'page': page};

      if (role != null) queryParams['role'] = role;
      if (isActive != null) queryParams['is_active'] = isActive;

      final response = await _dio.get(
        AppConfig.usersEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return {
        'results': (response.data['results'] as List)
            .map((u) => User.fromJson(u))
            .toList(),
        'count': response.data['count'],
      };
    } catch (e) {
      throw Exception('Failed to load users: $e');
    }
  }

  Future<User> getUser(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.usersEndpoint}$id/',
        options: Options(headers: headers),
      );
      return User.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load user: $e');
    }
  }

  Future<User> createUser(Map<String, dynamic> userData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.usersEndpoint,
        data: userData,
        options: Options(headers: headers),
      );
      return User.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  Future<User> updateUser(int id, Map<String, dynamic> userData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.usersEndpoint}$id/',
        data: userData,
        options: Options(headers: headers),
      );
      return User.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  Future<User> replaceUser(int id, Map<String, dynamic> userData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.put(
        '${AppConfig.usersEndpoint}$id/',
        data: userData,
        options: Options(headers: headers),
      );
      return User.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to replace user: $e');
    }
  }

  Future<void> deleteUser(int id) async {
    try {
      final headers = await _getHeaders();
      await _dio.delete(
        '${AppConfig.usersEndpoint}$id/',
        options: Options(headers: headers),
      );
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  Future<User> activateUser(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.usersEndpoint}$id/activate/',
        options: Options(headers: headers),
      );
      return User.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to activate user: $e');
    }
  }

  Future<User> deactivateUser(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.usersEndpoint}$id/deactivate/',
        options: Options(headers: headers),
      );
      return User.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to deactivate user: $e');
    }
  }

  Future<User> getCurrentUser() async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.usersEndpoint}me/',
        options: Options(headers: headers),
      );
      return User.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load current user: $e');
    }
  }
}
