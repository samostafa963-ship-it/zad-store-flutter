import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<ProductModel> _allProducts = [];
  List<ProductModel> _products = [];
  List<ProductModel> _categoryProducts = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = false;

  static const int _pageSize = 20;

  List<ProductModel> get products => _products;
  List<ProductModel> get categoryProducts => _categoryProducts;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;

  List<Map<String, dynamic>> _groupedProducts = [];
  List<Map<String, dynamic>> get groupedProducts => _groupedProducts;

  Future<void> fetchAllProducts() async {
    _isLoading = true;
    _allProducts = [];
    _products = [];
    notifyListeners();
    try {
      _allProducts = await _apiService.getAllProducts();
      _products = _allProducts.take(_pageSize).toList();
      _hasMore = _allProducts.length > _pageSize;
    } catch (e) {
      debugPrint("Provider Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreProducts() async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));
    final nextBatch =
        _allProducts.skip(_products.length).take(_pageSize).toList();
    _products.addAll(nextBatch);
    _hasMore = _products.length < _allProducts.length;
    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> fetchGroupedProducts(String categoryKey) async {
    _isLoading = true;
    _groupedProducts = [];
    notifyListeners();
    try {
      debugPrint('🔵 fetching grouped: $categoryKey');
      _groupedProducts = await _apiService.getGroupedProducts(categoryKey);
      debugPrint('🔵 grouped count: ${_groupedProducts.length}');
    } catch (e) {
      debugPrint("Provider Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchProductsByCategory(String categoryKey) async {
    _isLoading = true;
    _categoryProducts = [];
    notifyListeners();
    try {
      _categoryProducts = await _apiService.getProductsByCategory(categoryKey);
    } catch (e) {
      debugPrint("Provider Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
