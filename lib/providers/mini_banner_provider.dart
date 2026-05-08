import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MiniBannerModel {
  final String id, image;
  final int order;

  MiniBannerModel({
    required this.id,
    required this.image,
    required this.order,
  });

  factory MiniBannerModel.fromJson(Map<String, dynamic> json) {
    return MiniBannerModel(
      id: json['_id'] ?? '',
      image: json['image'] ?? '',
      order: json['order'] ?? 0,
    );
  }
}

class MiniBannerProvider extends ChangeNotifier {
  List<MiniBannerModel> _banners = [];
  bool _isLoading = false;

  List<MiniBannerModel> get banners => _banners;
  bool get isLoading => _isLoading;

  Future<void> fetchMiniBanners() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.get(Uri.parse(
          'https://zad-store-backend-production.up.railway.app/api/banners/mini'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _banners = (data['banners'] as List)
            .map((b) => MiniBannerModel.fromJson(b))
            .toList();
      }
    } catch (e) {
      debugPrint('MiniBanner error: $e');
    }
    _isLoading = false;
    notifyListeners();
  }
}
