class CategoryModel {
  final String id, name, categoryKey, colorClass, imageUrl;
  final int order;

  CategoryModel({
    required this.id,
    required this.name,
    required this.categoryKey,
    required this.colorClass,
    required this.imageUrl,
    required this.order,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? 'بدون اسم',
      categoryKey: json['category_key'] ?? json['_id'] ?? '',
      colorClass: json['color_class'] ?? '',
      imageUrl: json['image_url'] ?? '',
      order: json['order'] ?? 0,
    );
  }
}
