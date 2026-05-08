class ProductModel {
  final String id, name, description, image;
  final double price;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? 'بدون اسم',
      description: json['category'] ?? 'قسم عام',
      price: (json['price'] ?? 0).toDouble(),
      image: json['image'] ?? '',
    );
  }
}
