import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'dart:convert';

class OfflineService {
  static const String _productsKey = 'offline_products';
  static const String _ordersKey = 'offline_orders';
  static const String _categoriesKey = 'offline_categories';

  // Cache products for offline access
  Future<void> cacheProducts(List<Map<String, dynamic>> products) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_productsKey, jsonEncode(products));
  }

  Future<List<Map<String, dynamic>>?> getCachedProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_productsKey);
    if (data != null) {
      return List<Map<String, dynamic>>.from(jsonDecode(data));
    }
    return null;
  }

  // Cache categories
  Future<void> cacheCategories(List<Map<String, dynamic>> categories) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_categoriesKey, jsonEncode(categories));
  }

  Future<List<Map<String, dynamic>>?> getCachedCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_categoriesKey);
    if (data != null) {
      return List<Map<String, dynamic>>.from(jsonDecode(data));
    }
    return null;
  }

  // Store pending orders when offline
  Future<void> storePendingOrder(Map<String, dynamic> order) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_ordersKey);
    List<dynamic> orders = data != null ? jsonDecode(data) : [];
    orders.add(order);
    await prefs.setString(_ordersKey, jsonEncode(orders));
  }

  Future<List<Map<String, dynamic>>> getPendingOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_ordersKey);
    if (data != null) {
      return List<Map<String, dynamic>>.from(jsonDecode(data));
    }
    return [];
  }

  Future<void> clearPendingOrders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_ordersKey);
  }

  // Check connectivity
  Future<bool> isOnline() async {
    try {
      // Attempt a simple HTTP request to check connectivity
      final Dio dio = Dio();
      final response = await dio.get(
        'http://localhost:8000/api/health/',
        options: Options(
          sendTimeout: const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 3),
        ),
      );
      return response.statusCode == 200;
    } catch (e) {
      // If connection fails, we're offline
      return false;
    }
  }
}
