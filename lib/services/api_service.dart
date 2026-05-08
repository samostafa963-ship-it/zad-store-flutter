import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:zad_store/models/product.dart';
import 'package:zad_store/models/category.dart';

class ApiService {
  static const String baseUrl =
      "https://zad-store-backend-production.up.railway.app/api";

  // ── جيب كل المنتجات ──
  Future<List<ProductModel>> getAllProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((item) => ProductModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print("Error getAllProducts: $e");
      return [];
    }
  }

  // ── جيب المنتجات المجمعة ──
  Future<List<Map<String, dynamic>>> getGroupedProducts(
      String categoryKey) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/products/category/$categoryKey/grouped'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      print("Error getGroupedProducts: $e");
      return [];
    }
  }

  // ── جيب الأقسام ──
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/categories'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((item) => CategoryModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print("Error getCategories: $e");
      return [];
    }
  }

  // ── جيب منتجات قسم معين ──
  Future<List<ProductModel>> getProductsByCategory(String categoryKey) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/products/category/$categoryKey'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((item) => ProductModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print("Error getProductsByCategory: $e");
      return [];
    }
  }
}
