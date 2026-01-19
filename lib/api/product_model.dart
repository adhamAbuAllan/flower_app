import 'api_constants.dart';

class Product {
  final int id;
  final String name;
  final String description;
  final String price;
  final String media;
  final int isActive;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.media,
    required this.isActive,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'],
      media: json['media'],
      isActive: json['is_active'],
    );
  }

  // Helper to get full image URL since API returns relative path
  String get imageUrl => '${ServerConfig.storageUrl}/$media';
}
