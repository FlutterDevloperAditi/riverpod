// ============================================================================
// API Client - Network Layer
// ============================================================================
// Location: lib/core/network/api_client.dart
// Purpose: Centralized HTTP client for all API calls
// 
// This file handles:
// - HTTP requests/responses
// - Error handling with status codes
// - Request/response interceptors
// - Timeout configuration
// 
// Students: Modify this file to:
// - Change base URL for different environments (dev/staging/prod)
// - Add authentication headers
// - Add request/response logging
// - Customize timeout durations
// - Add custom interceptors for error handling
// ============================================================================

import 'package:dio/dio.dart';

/// Global API client based on Dio HTTP library.
///
/// This client provides:
/// - Automatic error handling with status codes
/// - Request/response interceptors
/// - Timeout management
/// - Base URL configuration
/// 
/// Architecture Note: This is kept free from Flutter imports to allow
/// reusability across all layers without platform dependencies.
class ApiClient {
  final Dio _dio;

  /// Creates an API client with optional Dio instance.
  /// 
  /// If [dio] is not provided, a new instance is created with default config.
  /// 
  /// Students: Pass a custom Dio instance for:
  /// - Unit testing with mock responses
  /// - Custom interceptors
  /// - Different configurations per environment
  ApiClient({Dio? dio}) : _dio = dio ?? Dio() {
    // Configure base URL for API endpoint
    // Students: Change this for different environments:
    // - Dev: 'https://dev-api.example.com'
    // - Staging: 'https://staging-api.example.com'
    // - Prod: 'https://api.example.com'
    _dio.options.baseUrl = 'https://dummyjson.com';
    
    // Connection timeout - time to establish connection
    // Students: Adjust based on your network requirements
    _dio.options.connectTimeout = const Duration(seconds: 10);
    
    // Response timeout - time to receive response after connection
    // Students: Increase for slow APIs or large payloads
    _dio.options.receiveTimeout = const Duration(seconds: 10);
    
    // Add interceptors for logging and error handling
    // Students: Uncomment and customize as needed
    _dio.interceptors.add(_createInterceptor());
  }

  /// Creates an interceptor for request/response/error handling.
  /// 
  /// This interceptor:
  /// - Logs all requests and responses (useful for debugging)
  /// - Handles HTTP errors with proper status codes
  /// - Formats error messages for UI display
  /// 
  /// Students: Customize this to:
  /// - Add authentication tokens to headers
  /// - Log requests in debug mode only
  /// - Transform error responses
  InterceptorsWrapper _createInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        // Log outgoing requests
        // Students: Add auth headers here if needed
        // options.headers['Authorization'] = 'Bearer $token';
        print('🌐 REQUEST[${options.method}] => ${options.path}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        // Log successful responses
        print('✅ RESPONSE[${response.statusCode}] => ${response.requestOptions.path}');
        return handler.next(response);
      },
      onError: (DioException error, handler) {
        // Handle HTTP errors with proper status codes
        // Students: Customize error messages based on your API
        print('❌ ERROR[${error.response?.statusCode}] => ${error.requestOptions.path}');
        
        final errorMessage = _handleError(error);
        
        // Return modified error with user-friendly message
        return handler.next(
          DioException(
            requestOptions: error.requestOptions,
            response: error.response,
            type: error.type,
            error: errorMessage,
          ),
        );
      },
    );
  }

  /// Handles Dio errors and returns user-friendly messages.
  /// 
  /// HTTP Status Codes:
  /// - 400: Bad Request - Invalid parameters
  /// - 401: Unauthorized - Authentication required
  /// - 403: Forbidden - Access denied
  /// - 404: Not Found - Resource doesn't exist
  /// - 408: Request Timeout - Server took too long
  /// - 500: Internal Server Error - Server issue
  /// - 502: Bad Gateway - Server down
  /// - 503: Service Unavailable - Server maintenance
  /// 
  /// Students: Add more status codes as per your API documentation
  String _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection.';
      
      case DioExceptionType.badResponse:
        // Handle HTTP status codes
        final statusCode = error.response?.statusCode;
        switch (statusCode) {
          case 400:
            return 'Bad request. Please check your input.';
          case 401:
            return 'Unauthorized. Please login again.';
          case 403:
            return 'Access forbidden. You don\'t have permission.';
          case 404:
            return 'Resource not found.';
          case 408:
            return 'Request timeout. Please try again.';
          case 500:
            return 'Internal server error. Please try again later.';
          case 502:
            return 'Bad gateway. Server is down.';
          case 503:
            return 'Service unavailable. Please try again later.';
          default:
            return 'Something went wrong. Status code: $statusCode';
        }
      
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      
      case DioExceptionType.badCertificate:
        return 'Security certificate error.';
      
      case DioExceptionType.unknown:
      default:
        return 'An unexpected error occurred: ${error.message}';
    }
  }

  /// Exposes the Dio instance for making HTTP requests.
  /// 
  /// Students: Use this to make API calls in your data sources:
  /// ```dart
  /// final response = await apiClient.dio.get('/endpoint');
  /// final data = response.data;
  /// ```
  Dio get dio => _dio;
}
