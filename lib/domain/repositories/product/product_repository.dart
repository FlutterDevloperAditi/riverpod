import '../../entities/product/product.dart';

/// Contract for product-related operations including pagination.
abstract class ProductRepository {
  /// Returns a page of products starting at the given offset with [limit].
  ///
  /// Implementations are responsible for caching and avoiding unnecessary
  /// network calls; callers simply request pages in order.
  Future<List<Product>> getProductsPage({
    required int page,
    required int limit,
  });
}


