import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';
import '../../models/product.dart';
import '../../models/category.dart';
import 'auth_service.dart';

class ProductService {
  final Dio _dio;
  final AuthService _authService;

  ProductService()
      : _dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl)),
        _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getAccessToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  // Categories
  Future<List<Category>> getCategories() async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        AppConfig.categoriesEndpoint,
        options: Options(headers: headers),
      );

      return (response.data['results'] as List)
          .map((cat) => Category.fromJson(cat))
          .toList();
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }

  Future<Category> getCategory(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.categoriesEndpoint}$id/',
        options: Options(headers: headers),
      );
      return Category.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load category: $e');
    }
  }

  Future<List<Category>> getCategoryTree() async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.categoriesEndpoint}tree/',
        options: Options(headers: headers),
      );

      return (response.data as List)
          .map((cat) => Category.fromJson(cat))
          .toList();
    } catch (e) {
      throw Exception('Failed to load category tree: $e');
    }
  }

  Future<Category> createCategory(Map<String, dynamic> categoryData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.categoriesEndpoint,
        data: categoryData,
        options: Options(headers: headers),
      );
      return Category.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create category: $e');
    }
  }

  Future<Category> updateCategory(int id, Map<String, dynamic> categoryData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.categoriesEndpoint}$id/',
        data: categoryData,
        options: Options(headers: headers),
      );
      return Category.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update category: $e');
    }
  }

  Future<Category> replaceCategory(int id, Map<String, dynamic> categoryData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.put(
        '${AppConfig.categoriesEndpoint}$id/',
        data: categoryData,
        options: Options(headers: headers),
      );
      return Category.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to replace category: $e');
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      final headers = await _getHeaders();
      await _dio.delete(
        '${AppConfig.categoriesEndpoint}$id/',
        options: Options(headers: headers),
      );
    } catch (e) {
      throw Exception('Failed to delete category: $e');
    }
  }

  // Products
  Future<Map<String, dynamic>> getProducts({
    int page = 1,
    int? categoryId,
    String? search,
    bool? isActive,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = <String, dynamic>{
        'page': page,
      };

      if (categoryId != null) queryParams['category'] = categoryId;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (isActive != null) queryParams['is_active'] = isActive;

      final response = await _dio.get(
        AppConfig.productsEndpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      return {
        'results': (response.data['results'] as List)
            .map((p) => Product.fromJson(p))
            .toList(),
        'count': response.data['count'],
        'next': response.data['next'],
        'previous': response.data['previous'],
      };
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  Future<Product> getProduct(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '${AppConfig.productsEndpoint}$id/',
        options: Options(headers: headers),
      );
      return Product.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load product: $e');
    }
  }

  Future<Product> createProduct(Map<String, dynamic> productData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        AppConfig.productsEndpoint,
        data: productData,
        options: Options(headers: headers),
      );
      return Product.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create product: $e');
    }
  }

  Future<Product> updateProduct(int id, Map<String, dynamic> productData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.patch(
        '${AppConfig.productsEndpoint}$id/',
        data: productData,
        options: Options(headers: headers),
      );
      return Product.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  Future<Product> replaceProduct(int id, Map<String, dynamic> productData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.put(
        '${AppConfig.productsEndpoint}$id/',
        data: productData,
        options: Options(headers: headers),
      );
      return Product.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to replace product: $e');
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      final headers = await _getHeaders();
      await _dio.delete(
        '${AppConfig.productsEndpoint}$id/',
        options: Options(headers: headers),
      );
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }
}
