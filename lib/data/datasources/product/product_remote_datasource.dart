// ============================================================================
// Product Remote Data Source
// ============================================================================
// Location: lib/data/datasources/remote/product_remote_datasource.dart
// Purpose: Fetch product data from external API
// 
// This data source:
// - Communicates with DummyJSON API for products
// - Handles API requests and responses
// - Transforms JSON to ProductModel
// - Throws errors for failed requests
// 
// Students: Modify this file to:
// - Change API endpoint for your backend
// - Add authentication headers
// - Handle different API response formats
// - Add more API methods (search, filter, etc.)
// ============================================================================

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../models/product/product_model.dart';

/// Remote data source responsible for fetching products from API.
/// 
/// This class handles all product-related API calls and is the ONLY place
/// where network requests for products are made.
/// 
/// Architecture Note: This is part of the Data Layer in Clean Architecture.
/// It knows about:
/// - Network layer (ApiClient)
/// - Data models (ProductModel)
/// 
/// It does NOT know about:
/// - Domain entities (Product)
/// - UI layer (screens, widgets)
/// - Application layer (providers)
class ProductRemoteDataSource {
  final ApiClient _client;

  /// Creates a remote data source with the given API client.
  /// 
  /// Students: The ApiClient is injected via dependency injection,
  /// making this class testable with mock clients.
  ProductRemoteDataSource(this._client);

  /// Fetches a page of products from the API.
  /// 
  /// Parameters:
  /// - [page]: Page number (1-based indexing)
  /// - [limit]: Number of products per page
  /// 
  /// Returns: List of ProductModel objects
  /// Throws: DioException if network request fails
  /// 
  /// API Endpoint: GET /products?limit=X&skip=Y
  /// 
  /// Students: Modify this method to:
  /// - Add search/filter parameters
  /// - Change pagination logic (offset vs cursor)
  /// - Add sorting options
  /// - Handle different API structures
  Future<List<ProductModel>> getProductsPage({
    required int page,
    required int limit,
  }) async {
    // Calculate skip value for pagination
    // Example: Page 1 with limit 20 => skip 0
    //          Page 2 with limit 20 => skip 20
    //          Page 3 with limit 20 => skip 40
    final skip = (page - 1) * limit;
    
    try {
      // Make GET request to API
      // Students: Add more query parameters as needed:
      // - 'search': searchTerm,
      // - 'category': categoryId,
      // - 'sortBy': 'price',
      // - 'order': 'asc',
      final Response<dynamic> response = await _client.dio.get(
        '/products',
        queryParameters: {
          'limit': limit,
          'skip': skip,
        },
      );

      // Parse response data
      // Students: Adjust this based on your API response structure
      // Current structure: { "products": [...], "total": 100, "skip": 0, "limit": 20 }
      final data = response.data as Map<String, dynamic>;
      final List<dynamic> productsJson = data['products'] as List<dynamic>;
      
      // Transform JSON array to ProductModel list
      return productsJson
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      // Rethrow Dio exceptions with context
      // The ApiClient interceptor already formatted the error message
      throw Exception('Failed to fetch products: ${e.error}');
    } catch (e) {
      // Handle unexpected errors (parsing, null values, etc.)
      throw Exception('Unexpected error fetching products: $e');
    }
  }
  
  // Students: Add more API methods here as needed:
  
  // /// Fetches a single product by ID.
  // Future<ProductModel> getProductById(int id) async {
  //   final response = await _client.dio.get('/products/$id');
  //   return ProductModel.fromJson(response.data);
  // }
  
  // /// Searches products by query.
  // Future<List<ProductModel>> searchProducts(String query) async {
  //   final response = await _client.dio.get('/products/search',
  //     queryParameters: {'q': query});
  //   final data = response.data as Map<String, dynamic>;
  //   final List<dynamic> productsJson = data['products'];
  //   return productsJson.map((e) => ProductModel.fromJson(e)).toList();
  // }
}
