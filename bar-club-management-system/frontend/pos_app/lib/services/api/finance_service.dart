import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';
import '../../models/finance.dart';
import 'auth_service.dart';

class FinanceService {
  final Dio _dio;
  final AuthService _authService;

  FinanceService()
      : _dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl)),
        _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getAccessToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<Map<String, dynamic>> getCashUps({int page = 1, int? bartillId}) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{'page': page};
      if (bartillId != null) queryParams['bartill'] = bartillId;

      final response = await _dio.get(
        AppConfig.cashUpsEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to load cash-ups: $e');
    }
  }

  Future<CashUp> createCashUp(Map<String, dynamic> cashUpData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.cashUpsEndpoint,
        data: cashUpData,
        options: Options(headers: headers),
      );
      return CashUp.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create cash-up: $e');
    }
  }

  Future<CashUp> getCashUp(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.cashUpsEndpoint}$id/',
        options: Options(headers: headers),
      );
      return CashUp.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load cash-up: $e');
    }
  }

  Future<CashUp> updateCashUp(int id, Map<String, dynamic> cashUpData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.cashUpsEndpoint}$id/',
        data: cashUpData,
        options: Options(headers: headers),
      );
      return CashUp.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update cash-up: $e');
    }
  }

  Future<void> deleteCashUp(int id) async {
    try {
      final headers = await _getHeaders();
      await _dio.delete(
        '${AppConfig.cashUpsEndpoint}$id/',
        options: Options(headers: headers),
      );
    } catch (e) {
      throw Exception('Failed to delete cash-up: $e');
    }
  }

  Future<List<Expense>> getExpenses({
    int page = 1,
    String? status,
    int? storeId,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{'page': page};
      if (status != null) queryParams['status'] = status;
      if (storeId != null) queryParams['store'] = storeId;

      final response = await _dio.get(
        AppConfig.expensesEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return (response.data['results'] as List)
          .map((e) => Expense.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('Failed to load expenses: $e');
    }
  }

  Future<Expense> createExpense(Expense expense) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.expensesEndpoint,
        data: expense.toJson(),
        options: Options(headers: headers),
      );
      return Expense.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create expense: $e');
    }
  }

  Future<Expense> getExpense(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.expensesEndpoint}$id/',
        options: Options(headers: headers),
      );
      return Expense.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load expense: $e');
    }
  }

  Future<Expense> updateExpenseStatus(int id, String status) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.expensesEndpoint}$id/',
        data: {'status': status},
        options: Options(headers: headers),
      );
      return Expense.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }

  Future<void> deleteExpense(int id) async {
    try {
      final headers = await _getHeaders();
      await _dio.delete(
        '${AppConfig.expensesEndpoint}$id/',
        options: Options(headers: headers),
      );
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }

  // Custom action
  Future<Expense> approveExpense(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '${AppConfig.expensesEndpoint}$id/approve/',
        options: Options(headers: headers),
      );
      return Expense.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to approve expense: $e');
    }
  }

  // Till Sessions
  Future<Map<String, dynamic>> getTillSessions({int? barTillId, String? status}) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{};
      if (barTillId != null) queryParams['bar_till'] = barTillId;
      if (status != null) queryParams['status'] = status;

      final response = await _dio.get(
        AppConfig.tillSessionsEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to load till sessions: $e');
    }
  }

  Future<TillSession> createTillSession(Map<String, dynamic> sessionData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.tillSessionsEndpoint,
        data: sessionData,
        options: Options(headers: headers),
      );
      return TillSession.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create till session: $e');
    }
  }

  Future<TillSession> updateTillSession(int id, Map<String, dynamic> sessionData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.tillSessionsEndpoint}$id/',
        data: sessionData,
        options: Options(headers: headers),
      );
      return TillSession.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update till session: $e');
    }
  }

  Future<void> createPayment(Map<String, dynamic> paymentData) async {
    try {
      final headers = await _getHeaders();
      await _dio.post(
        AppConfig.paymentsEndpoint,
        data: paymentData,
        options: Options(headers: headers),
      );
    } catch (e) {
      throw Exception('Failed to create payment: $e');
    }
  }
}
