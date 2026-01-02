import '../../../domain/entities/product/product.dart';

/// API model for products as returned by the DummyJSON endpoint.
///
/// This is intentionally separate from the domain [Product] entity to keep the
/// domain layer free from API-specific concerns.
class ProductModel {
  final int id;
  final String title;
  final String description;
  final num price;
  final String thumbnail;

  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.thumbnail,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      price: json['price'] as num,
      thumbnail: json['thumbnail'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'thumbnail': thumbnail,
    };
  }

  Product toEntity() {
    return Product(
      id: id,
      title: title,
      description: description,
      price: price,
      thumbnailUrl: thumbnail,
    );
  }
}


