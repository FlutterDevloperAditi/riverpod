/// Domain entity representing a product.
///
/// Note: This is intentionally decoupled from any API or persistence models.
class Product {
  final int id;
  final String title;
  final String description;
  final num price;
  final String thumbnailUrl;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.thumbnailUrl,
  });
}


