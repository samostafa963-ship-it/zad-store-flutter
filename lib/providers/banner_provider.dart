import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class BannerModel {
  final String id, image, title;
  final int order;

  BannerModel({
    required this.id,
    required this.image,
    required this.title,
    required this.order,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['_id'] ?? '',
      image: json['image'] ?? '',
      title: json['title'] ?? '',
      order: json['order'] ?? 0,
    );
  }
}

class BannerProvider extends ChangeNotifier {
  List<BannerModel> _banners = [];
  bool _isLoading = false;

  List<BannerModel> get banners => _banners;
  bool get isLoading => _isLoading;

  Future<void> fetchBanners() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.get(Uri.parse(
          'https://zad-store-backend-production.up.railway.app/api/banners'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _banners = (data['banners'] as List)
            .map((b) => BannerModel.fromJson(b))
            .toList();
      }
    } catch (e) {
      debugPrint('Banner error: $e');
    }
    _isLoading = false;
    notifyListeners();
  }
}
