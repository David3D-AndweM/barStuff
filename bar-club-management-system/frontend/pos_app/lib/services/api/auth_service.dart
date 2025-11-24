import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/config/app_config.dart';
import '../../models/user.dart';

class AuthService {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  AuthService()
      : _dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl)),
        _storage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await _dio.post(
        AppConfig.tokenEndpoint,
        data: {
          'username': username,
          'password': password,
        },
      );

      final accessToken = response.data['access'];
      final refreshToken = response.data['refresh'];

      // Store tokens
      await _storage.write(key: AppConfig.accessTokenKey, value: accessToken);
      await _storage.write(key: AppConfig.refreshTokenKey, value: refreshToken);

      // Get user data
      final userData = await getCurrentUser(accessToken);

      return {
        'success': true,
        'user': userData,
        'access': accessToken,
        'refresh': refreshToken,
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'error': e.response?.data['detail'] ?? 'Login failed',
      };
    }
  }

  Future<User> getCurrentUser(String token) async {
    final response = await _dio.get(
      '${AppConfig.usersEndpoint}me/',
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
      ),
    );
    return User.fromJson(response.data);
  }

  Future<void> logout() async {
    await _storage.delete(key: AppConfig.accessTokenKey);
    await _storage.delete(key: AppConfig.refreshTokenKey);
    await _storage.delete(key: AppConfig.userDataKey);
  }

  Future<String?> getAccessToken() async {
    return await _storage.read(key: AppConfig.accessTokenKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null;
  }
}
