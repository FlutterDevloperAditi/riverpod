import '../../../core/usecase/usecase.dart';
import '../../entities/product/product.dart';
import '../../repositories/product/product_repository.dart';

class GetProductsPageParams {
  final int page;
  final int limit;

  const GetProductsPageParams({
    required this.page,
    required this.limit,
  });
}

/// Use case fetching a page of products.
class GetProductsPageUseCase
    implements UseCase<List<Product>, GetProductsPageParams> {
  final ProductRepository _repository;

  const GetProductsPageUseCase(this._repository);

  @override
  Future<List<Product>> call(GetProductsPageParams params) {
    return _repository.getProductsPage(
      page: params.page,
      limit: params.limit,
    );
  }
}


