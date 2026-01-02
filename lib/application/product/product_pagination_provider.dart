import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/product/product.dart';
import '../../domain/usecases/product/get_products_page_usecase.dart';
import '../di/di_providers.dart';

import '../core/network_status_provider.dart';

const _pageSize = 20;

class ProductPaginationState {
  final List<Product> products;
  final int nextPage;
  final bool hasMore;
  final bool isLoading;
  final String? error;
  final bool pendingNetworkResume;

  const ProductPaginationState({
    required this.products,
    required this.nextPage,
    required this.hasMore,
    required this.isLoading,
    this.error,
    this.pendingNetworkResume = false,
  });

  factory ProductPaginationState.initial() => const ProductPaginationState(
        products: [],
        nextPage: 1,
        hasMore: true,
        isLoading: false,
      );

  ProductPaginationState copyWith({
    List<Product>? products,
    int? nextPage,
    bool? hasMore,
    bool? isLoading,
    String? error,
    bool? pendingNetworkResume,
  }) {
    return ProductPaginationState(
      products: products ?? this.products,
      nextPage: nextPage ?? this.nextPage,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      pendingNetworkResume:
          pendingNetworkResume ?? this.pendingNetworkResume,
    );
  }
}

class ProductPaginationNotifier
    extends AsyncNotifier<ProductPaginationState> {
  @override
  Future<ProductPaginationState> build() async {
    // Subscribe to network status to resume pending fetches automatically.
    ref.listen<NetworkStatus>(networkStatusProvider, (prev, next) {
      final current = state.valueOrNull;
      if (current == null) return;
      if (next == NetworkStatus.online &&
          current.pendingNetworkResume &&
          !current.isLoading) {
        loadNextPage(resumeFromOffline: true);
      }
    });

    return ProductPaginationState.initial();
  }

  Future<void> refresh() async {
    state = AsyncData(ProductPaginationState.initial());
    await loadNextPage();
  }

  Future<void> loadNextPage({bool resumeFromOffline = false}) async {
    final current = state.valueOrNull ?? ProductPaginationState.initial();
    if (!current.hasMore || current.isLoading) {
      return;
    }

    state = AsyncData(
      current.copyWith(
        isLoading: true,
        error: resumeFromOffline ? current.error : null,
        pendingNetworkResume: false,
      ),
    );

    try {
      final usecase = ref.read(getProductsPageUseCaseProvider);
      final products = await usecase(
        GetProductsPageParams(page: current.nextPage, limit: _pageSize),
      );
      state = AsyncData(
        current.copyWith(
          isLoading: false,
          products: [...current.products, ...products],
          nextPage: current.nextPage + 1,
          hasMore: products.length == _pageSize,
          error: null,
        ),
      );
    } catch (e, st) {
      // Keep existing items; mark pending if offline.
      final isOffline =
          ref.read(networkStatusProvider) == NetworkStatus.offline;
      state = AsyncError(e, st);
      state = AsyncData(
        current.copyWith(
          isLoading: false,
          error: e.toString(),
          pendingNetworkResume: isOffline,
        ),
      );
    } finally {
      // No global loader to hide
    }
  }
}

final productPaginationProvider = AsyncNotifierProvider<
    ProductPaginationNotifier, ProductPaginationState>(
  ProductPaginationNotifier.new,
);


