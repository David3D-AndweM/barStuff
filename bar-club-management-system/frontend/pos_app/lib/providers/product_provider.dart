import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/category.dart' as models;
import '../services/api/product_service.dart';

class ProductProvider with ChangeNotifier {
  final ProductService _productService = ProductService();

  List<Product> _products = [];
  List<models.Category> _categories = [];
  bool _isLoading = false;
  String? _error;
  int _totalCount = 0;
  String? _searchQuery;
  int? _selectedCategoryId;

  List<Product> get products => _products;
  List<models.Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalCount => _totalCount;
  String? get searchQuery => _searchQuery;
  int? get selectedCategoryId => _selectedCategoryId;

  Future<void> loadCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await _productService.getCategories();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load categories: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadProducts({
    int page = 1,
    int? categoryId,
    String? search,
  }) async {
    _isLoading = true;
    _error = null;
    _searchQuery = search;
    _selectedCategoryId = categoryId;
    notifyListeners();

    try {
      final result = await _productService.getProducts(
        page: page,
        categoryId: categoryId,
        search: search,
        isActive: true,
      );

      _products = ((result['results'] ?? []) as List)
          .map((json) => Product.fromJson(json as Map<String, dynamic>))
          .toList();
      _totalCount = result['count'] as int? ?? 0;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load products: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Product?> getProduct(int id) async {
    try {
      return await _productService.getProduct(id);
    } catch (e) {
      _error = 'Failed to load product: $e';
      notifyListeners();
      return null;
    }
  }

  void clearFilters() {
    _searchQuery = null;
    _selectedCategoryId = null;
    loadProducts();
  }

  void searchProducts(String query) {
    loadProducts(search: query);
  }

  void filterByCategory(int? categoryId) {
    loadProducts(categoryId: categoryId);
  }

  Future<bool> createProduct(Map<String, dynamic> productData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final product = await _productService.createProduct(productData);
      _products.insert(0, product);
      _totalCount++;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to create product: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(int id, Map<String, dynamic> productData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final product = await _productService.updateProduct(id, productData);
      final index = _products.indexWhere((p) => p.id == id);
      if (index >= 0) {
        _products[index] = product;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update product: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _productService.deleteProduct(id);
      _products.removeWhere((p) => p.id == id);
      _totalCount--;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete product: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
