// ============================================================================
// Product Repository Implementation
// ============================================================================
// Location: lib/data/repositories/product_repository_impl.dart
// Purpose: Implement ProductRepository interface with caching strategy
// 
// This repository:
// - Coordinates between remote and local data sources
// - Implements cache-first strategy for better performance
// - Handles data transformation (Model -> Entity)
// - Manages offline functionality
// 
// Caching Strategy:
// 1. Check local cache first
// 2. Return cached data if available (instant load)
// 3. Fetch from API if cache miss
// 4. Store API response in cache
// 5. Return data to caller
// 
// Students: This demonstrates the Repository Pattern.
// You can modify to:
// - Implement different caching strategies (LRU, time-based)
// - Add cache invalidation logic
// - Handle partial data scenarios
// - Add data synchronization
// ============================================================================

import '../../../domain/entities/product/product.dart';
import '../../../domain/repositories/product/product_repository.dart';
import '../../datasources/product/product_local_datasource.dart';
import '../../datasources/product/product_remote_datasource.dart';

/// Concrete implementation of ProductRepository.
/// 
/// This class is the bridge between:
/// - Domain Layer (what business logic needs)
/// - Data Layer (how data is fetched/stored)
/// 
/// Responsibilities:
/// 1. Fetch products from remote API
/// 2. Cache products locally
/// 3. Convert ProductModel (data) to Product (domain)
/// 4. Handle errors and fallbacks
/// 
/// Architecture Benefits:
/// - Domain layer doesn't know about API or cache
/// - Easy to swap data sources (mock, different API)
/// - Testable with dependency injection
/// 
/// Students: This is a core Clean Architecture concept.
/// The repository hides implementation details from business logic.
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remote;
  final ProductLocalDataSource _local;

  /// Creates repository with required data sources.
  /// 
  /// Parameters:
  /// - [remote]: Data source for API calls
  /// - [local]: Data source for caching
  /// 
  /// Students: Both dependencies are injected, allowing:
  /// - Easy unit testing with mocks
  /// - Flexibility to change implementations
  /// - No tight coupling to specific data sources
  ProductRepositoryImpl({
    required ProductRemoteDataSource remote,
    required ProductLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  /// Fetches a page of products with cache-first strategy.
  /// 
  /// Flow:
  /// 1. Try to get from local cache (fast)
  /// 2. If cache hit, return immediately
  /// 3. If cache miss, fetch from API (slow)
  /// 4. Cache the API response
  /// 5. Return products
  /// 
  /// Parameters:
  /// - [page]: Page number (1-indexed)
  /// - [limit]: Products per page
  /// 
  /// Returns: List of Product entities (domain layer)
  /// 
  /// Benefits of this approach:
  /// - Instant loading from cache (great UX)
  /// - Offline support (cached data available)
  /// - Reduced API calls (saves bandwidth)
  /// - Lower server load
  /// 
  /// Students: Modify this to:
  /// - Add cache expiration (e.g., 1 hour)
  /// - Force refresh option (bypass cache)
  /// - Parallel fetch (cache + network, update when ready)
  /// - Optimistic updates
  @override
  Future<List<Product>> getProductsPage({
    required int page,
    required int limit,
  }) async {
    try {
      // STEP 1: Try cache first (cache-first strategy)
      // This provides instant loading for previously viewed pages
      final cached = await _local.getCachedPage(page);
      
      if (cached != null) {
        // Cache hit! Return data immediately
        // Students: Consider adding:
        // - Background refresh to update stale data
        // - Cache age validation
        print('📦 Cache HIT for page $page - ${cached.length} products');
        return cached.map((model) => model.toEntity()).toList();
      }

      print('❌ Cache MISS for page $page - fetching from API');
      
      // STEP 2: Cache miss - fetch from remote API
      // This will throw if network error or API failure
      final remoteModels = await _remote.getProductsPage(
        page: page,
        limit: limit,
      );
      
      print('✅ API SUCCESS - received ${remoteModels.length} products');

      // STEP 3: Cache the fetched data for future use
      // This happens asynchronously - we don't wait for it
      // Students: Consider making this await to ensure cache is updated
      _local.cachePage(page: page, products: remoteModels);
      
      // STEP 4: Transform data models to domain entities
      // ProductModel (data layer) -> Product (domain layer)
      // This separation allows domain to stay independent of data structure
      return remoteModels.map((model) => model.toEntity()).toList();
    } catch (e) {
      // Handle errors appropriately
      // Students: Add specific error handling:
      // - Network errors -> return cached data if available
      // - API errors -> log and rethrow
      // - Parse errors -> clear corrupted cache
      print('❌ Error fetching products: $e');
      rethrow;
    }
  }
  
  // Students: Add more repository methods as needed:
  
  // /// Clears all cached products (useful for logout or refresh).
  // Future<void> clearCache() async {
  //   await _local.clear();
  // }
  
  // /// Forces a refresh by fetching from API and updating cache.
  // Future<List<Product>> refreshPage(int page, int limit) async {
  //   final products = await _remote.getProductsPage(page: page, limit: limit);
  //   await _local.cachePage(page: page, products: products);
  //   return products.map((e) => e.toEntity()).toList();
  // }
  
  // /// Gets a single product by ID (fetches all pages if needed).
  // Future<Product?> getProductById(int id) async {
  //   // Try to find in cache first
  //   // If not found, fetch from API
  //   // This is an example of repository-level logic
  // }
}
