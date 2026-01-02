// ============================================================================
// Product Local Data Source
// ============================================================================
// Location: lib/data/datasources/local/product_local_datasource.dart
// Purpose: Cache product data locally for offline access
// 
// This data source:
// - Stores product pages in Hive database
// - Retrieves cached products instantly
// - Enables offline functionality
// - Reduces network calls
// 
// Students: Modify this file to:
// - Add expiration time for cache
// - Implement cache invalidation
// - Add search in cached data
// - Store additional metadata
// ============================================================================

import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/constants/app_keys.dart';
import '../../models/product/product_model.dart';

/// Local data source that caches product pages in Hive database.
/// 
/// Caching Strategy:
/// - Each page is stored separately with a unique key
/// - Cache is checked before making network requests
/// - Cached data is returned immediately for instant loading
/// 
/// Architecture Note: This is part of the Data Layer.
/// It knows about:
/// - Storage layer (Hive Box)
/// - Data models (ProductModel)
/// 
/// It does NOT know about:
/// - Domain entities (Product)
/// - Network layer (API calls)
/// - UI layer (screens)
class ProductLocalDataSource {
  final Box _cacheBox;

  /// Creates a local data source with the given Hive box.
  /// 
  /// Students: The Box is injected via dependency injection,
  /// allowing easy testing with mock boxes.
  ProductLocalDataSource(this._cacheBox);

  /// Generates a unique storage key for each page.
  /// 
  /// Format: "product_page_1", "product_page_2", etc.
  /// 
  /// Students: Modify this to include:
  /// - Timestamp for cache expiration
  /// - User ID for user-specific caching
  /// - Filter/sort parameters
  String _pageKey(int page) => '${AppKeys.storageKeyProductPagePrefix}$page';

  /// Caches a page of products to local storage.
  /// 
  /// Parameters:
  /// - [page]: Page number to cache
  /// - [products]: List of products to store
  /// 
  /// Storage Format: JSON array of product objects
  /// 
  /// Students: Enhance this method to:
  /// - Add timestamp for cache validation
  /// - Implement LRU (Least Recently Used) eviction
  /// - Compress data to save space
  /// - Encrypt sensitive product data
  Future<void> cachePage({
    required int page,
    required List<ProductModel> products,
  }) async {
    try {
      // Convert ProductModel list to JSON array
      // Each product is converted to a Map<String, dynamic>
      final serialized = products.map((e) => e.toJson()).toList();
      
      // Store in Hive box with page-specific key
      // Students: Add metadata like timestamp:
      // await _cacheBox.put(_pageKey(page), {
      //   'data': serialized,
      //   'timestamp': DateTime.now().millisecondsSinceEpoch,
      // });
      await _cacheBox.put(_pageKey(page), serialized);
    } catch (e) {
      // Log error but don't throw - caching should not break the app
      print('⚠️ Failed to cache products for page $page: $e');
    }
  }

  /// Retrieves cached products for a specific page.
  /// 
  /// Parameters:
  /// - [page]: Page number to retrieve
  /// 
  /// Returns:
  /// - List of ProductModel if cache exists
  /// - null if cache doesn't exist or is invalid
  /// 
  /// Students: Enhance this method to:
  /// - Check cache expiration (e.g., 1 hour old)
  /// - Validate cache integrity
  /// - Return partial data if some products are corrupted
  Future<List<ProductModel>?> getCachedPage(int page) async {
    try {
      // Retrieve data from Hive box
      final dynamic raw = _cacheBox.get(_pageKey(page));
      
      // Return null if no cache exists
      if (raw == null) return null;
      
      // Students: Add cache expiration check:
      // if (raw is Map) {
      //   final timestamp = raw['timestamp'] as int;
      //   final cacheAge = DateTime.now().millisecondsSinceEpoch - timestamp;
      //   if (cacheAge > Duration(hours: 1).inMilliseconds) {
      //     return null; // Cache expired
      //   }
      //   raw = raw['data'];
      // }
      
      // Parse JSON array to List<dynamic>
      final List<dynamic> rawList = raw as List<dynamic>;
      
      // Convert each JSON object to ProductModel
      return rawList
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // If parsing fails, return null to trigger fresh fetch
      // This handles corrupted cache gracefully
      print('⚠️ Failed to retrieve cached products for page $page: $e');
      return null;
    }
  }

  /// Clears all cached products.
  /// 
  /// Use cases:
  /// - User logout (clear personalized data)
  /// - Manual cache invalidation
  /// - Storage cleanup
  /// 
  /// Students: Modify this to:
  /// - Clear only expired cache
  /// - Clear cache older than X days
  /// - Implement selective clearing (by category, etc.)
  Future<void> clear() async {
    try {
      await _cacheBox.clear();
    } catch (e) {
      print('⚠️ Failed to clear product cache: $e');
    }
  }
  
  // Students: Add more cache management methods:
  
  // /// Checks if cache exists for a page.
  // bool hasCachedPage(int page) {
  //   return _cacheBox.containsKey(_pageKey(page));
  // }
  
  // /// Gets all cached page numbers.
  // List<int> getCachedPages() {
  //   final keys = _cacheBox.keys.where((k) => k.toString().startsWith(AppKeys.storageKeyProductPagePrefix));
  //   return keys.map((k) => int.parse(k.toString().split('_').last)).toList();
  // }
  
  // /// Removes cache for a specific page.
  // Future<void> removePage(int page) async {
  //   await _cacheBox.delete(_pageKey(page));
  // }
}
