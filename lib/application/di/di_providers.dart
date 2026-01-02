// ============================================================================
// Dependency Injection Providers
// ============================================================================
// Location: lib/application/providers/di_providers.dart
// Purpose: Centralized dependency injection and object graph assembly
// 
// This file contains all Riverpod providers that:
// - Create and manage singleton instances
// - Define dependencies between objects
// - Enable dependency injection throughout the app
// - Make code testable by allowing mock implementations
// 
// Provider Hierarchy (bottom-up):
// 1. Core: API client, encryption, storage boxes
// 2. Data Sources: Remote and local data access
// 3. Repositories: Business logic implementation
// 4. Use Cases: Specific business operations
// 
// Students: Understanding this file is KEY to:
// - How the app wires together
// - Where to add new dependencies
// - How to inject mocks for testing
// - Managing object lifecycles
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/app_keys.dart';
import '../../core/encryption/encryption_service.dart';
import '../../core/network/api_client.dart';
import '../../domain/repositories/auth/auth_repository.dart';
import '../../domain/repositories/product/product_repository.dart';
import '../../domain/usecases/product/get_products_page_usecase.dart';
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/register_usecase.dart';
import '../../data/datasources/auth/auth_local_datasource.dart';
import '../../data/datasources/product/product_local_datasource.dart';
import '../../data/datasources/product/product_remote_datasource.dart';
import '../../data/repositories/auth/auth_repository_impl.dart';
import '../../data/repositories/product/product_repository_impl.dart';

// ============================================================================
// LAYER 1: CORE DEPENDENCIES
// ============================================================================
// These are the foundational services that don't depend on anything else.
// They are created once and reused throughout the app.
// 
// Students: Add new core services here (analytics, logging, etc.)
// ============================================================================

/// Provides HTTP client for making API calls.
/// 
/// Lifecycle: Singleton (created once, reused everywhere)
/// Dependencies: None
/// 
/// Students: To customize API client:
/// ```dart
/// final apiClientProvider = Provider<ApiClient>((ref) {
///   return ApiClient(); // Add custom Dio instance if needed
/// });
/// ```
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

/// Provides encryption service for securing user data.
/// 
/// Lifecycle: Singleton
/// Dependencies: None
/// 
/// Security Note: This uses AES-256 encryption.
/// For production, consider using platform secure storage:
/// - iOS: Keychain
/// - Android: KeyStore
/// 
/// Students: This is used by AuthLocalDataSource for encrypting passwords.
final encryptionServiceProvider = Provider<EncryptionService>(
  (ref) => EncryptionService.defaultInstance(),
);

// ============================================================================
// LAYER 2: STORAGE PROVIDERS
// ============================================================================
// These provide access to local storage mechanisms.
// They are initialized in main() before the app starts.
// 
// Students: Add new storage boxes here for caching other data types
// ============================================================================

/// Provides Hive box for app-level settings.
/// 
/// Stores:
/// - Theme mode (light/dark/system)
/// - Locale preference (en/hi/fr/es/de)
/// 
/// Location: Device application documents directory
/// Lifecycle: Opened in main(), accessed via provider
/// 
/// Students: To store new app settings:
/// 1. Define key in AppKeys
/// 2. Use this box to put/get values
/// 3. Create a StateNotifier to manage the value
final appBoxProvider = Provider<Box>((ref) => Hive.box(AppKeys.hiveBoxApp));

/// Provides Hive box for caching product data.
/// 
/// Stores:
/// - Product pages (key: "product_page_1", "product_page_2", etc.)
/// - Each page contains list of product JSON objects
/// 
/// Purpose: Enable offline access and instant loading
/// Lifecycle: Opened in main(), accessed via provider
/// 
/// Students: To cache other API data:
/// 1. Open new box in main(): Hive.openBox('my_cache')
/// 2. Create provider here: final myCacheBox = Provider...
/// 3. Create local data source using this box
final productsCacheBoxProvider = Provider<Box>(
  (ref) => Hive.box(AppKeys.hiveBoxProductsCache),
);

final flutterSecureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

// ============================================================================
// LAYER 3: DATA SOURCES
// ============================================================================
// These handle direct data access (API calls, local storage).
// Each data source has a single responsibility.
// 
// Students: Add new data sources when you need to:
// - Call a new API endpoint
// - Cache different types of data
// - Access a new storage mechanism
// ============================================================================

/// Provides authentication local data source.
/// 
/// Responsibilities:
/// - Store/retrieve encrypted user credentials
/// - Verify login credentials
/// - Manage login session state
/// 
/// Dependencies:
/// - SharedPreferences: For persistent storage
/// - EncryptionService: For encrypting sensitive data
/// 
/// Students: For remote auth, create AuthRemoteDataSource:
/// ```dart
/// final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
///   (ref) => AuthRemoteDataSource(ref.watch(apiClientProvider)),
/// );
/// ```
final authLocalDataSourceProvider = Provider<AuthLocalDataSource>(
  (ref) => AuthLocalDataSource(
    storage: ref.watch(flutterSecureStorageProvider),
    encryptionService: ref.watch(encryptionServiceProvider),
  ),
);

/// Provides product local data source for caching.
/// 
/// Responsibilities:
/// - Cache product pages in Hive
/// - Retrieve cached products
/// - Clear cache when needed
/// 
/// Dependencies:
/// - Hive Box: For local storage
/// 
/// Students: This enables offline-first functionality.
/// Cached data is checked before making API calls.
final productLocalDataSourceProvider = Provider<ProductLocalDataSource>(
  (ref) => ProductLocalDataSource(ref.watch(productsCacheBoxProvider)),
);

/// Provides product remote data source for API calls.
/// 
/// Responsibilities:
/// - Fetch products from DummyJSON API
/// - Handle API errors
/// - Parse JSON responses
/// 
/// Dependencies:
/// - ApiClient: For making HTTP requests
/// 
/// Students: To call different API endpoints:
/// 1. Add method in this data source class
/// 2. Use the injected ApiClient
/// 3. Handle errors appropriately
final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>(
  (ref) => ProductRemoteDataSource(ref.watch(apiClientProvider)),
);

// ============================================================================
// LAYER 4: REPOSITORIES
// ============================================================================
// Repositories implement domain contracts and coordinate data sources.
// They bridge the gap between domain (business logic) and data (storage/API).
// 
// Students: Repositories are where you:
// - Implement business logic
// - Coordinate multiple data sources
// - Transform data models to domain entities
// - Handle errors and fallbacks
// ============================================================================

/// Provides authentication repository implementation.
/// 
/// Implements: AuthRepository interface from domain layer
/// 
/// Responsibilities:
/// - User registration with validation
/// - User login with credential verification
/// - Session management (logout, current user)
/// - Error handling with user-friendly messages
/// 
/// Dependencies:
/// - AuthLocalDataSource: For storing/retrieving user data
/// 
/// Students: For remote API auth:
/// ```dart
/// final authRepositoryProvider = Provider<AuthRepository>(
///   (ref) => AuthRepositoryImpl(
///     ref.watch(authLocalDataSourceProvider),
///     ref.watch(authRemoteDataSourceProvider), // Add remote source
///   ),
/// );
/// ```
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(authLocalDataSourceProvider)),
);

/// Provides product repository implementation.
/// 
/// Implements: ProductRepository interface from domain layer
/// 
/// Responsibilities:
/// - Fetch products with pagination
/// - Cache products locally
/// - Implement cache-first strategy
/// - Transform ProductModel to Product entity
/// 
/// Dependencies:
/// - ProductRemoteDataSource: For API calls
/// - ProductLocalDataSource: For caching
/// 
/// Students: This demonstrates the Repository Pattern.
/// The repository hides data source details from business logic.
final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepositoryImpl(
    remote: ref.watch(productRemoteDataSourceProvider),
    local: ref.watch(productLocalDataSourceProvider),
  ),
);

// ============================================================================
// LAYER 5: USE CASES
// ============================================================================
// Use cases represent specific business operations.
// Each use case does ONE thing and does it well.
// 
// Benefits:
// - Clear business logic boundaries
// - Easy to test in isolation
// - Reusable across different parts of the app
// 
// Students: Create a new use case when you have:
// - A specific business operation
// - Logic that might be reused
// - Complex operation that deserves its own class
// ============================================================================

/// Provides user registration use case.
/// 
/// Operation: Register a new user account
/// 
/// Input: RegisterParams {name, email, password}
/// Output: User entity
/// Errors: Exception with validation/registration errors
/// 
/// Students: Use cases are called from providers:
/// ```dart
/// final usecase = ref.read(registerUseCaseProvider);
/// final user = await usecase(RegisterParams(...));
/// ```
final registerUseCaseProvider = Provider<RegisterUseCase>(
  (ref) => RegisterUseCase(ref.watch(authRepositoryProvider)),
);

/// Provides user login use case.
/// 
/// Operation: Authenticate user and create session
/// 
/// Input: LoginParams {email, password}
/// Output: User entity
/// Errors: Exception with authentication errors
/// 
/// Students: This use case validates credentials and persists session.
final loginUseCaseProvider = Provider<LoginUseCase>(
  (ref) => LoginUseCase(ref.watch(authRepositoryProvider)),
);

/// Provides product fetching use case.
/// 
/// Operation: Fetch a page of products
/// 
/// Input: GetProductsPageParams {page, limit}
/// Output: List<Product> entities
/// Errors: Exception with network/API errors
/// 
/// Students: This use case is used by ProductPaginationProvider
/// to load products with infinite scroll.
final getProductsPageUseCaseProvider = Provider<GetProductsPageUseCase>(
  (ref) => GetProductsPageUseCase(ref.watch(productRepositoryProvider)),
);

// ============================================================================
// Students: How to Add a New Feature
// ============================================================================
// 
// Example: Adding a "Favorites" feature
// 
// 1. Define Domain (lib/domain/)
//    - Entity: Favorite {productId, userId, timestamp}
//    - Repository: abstract class FavoriteRepository
//    - Use Case: AddFavoriteUseCase, RemoveFavoriteUseCase
// 
// 2. Implement Data Layer (lib/data/)
//    - Local Data Source: FavoriteLocalDataSource (Hive)
//    - Repository Impl: FavoriteRepositoryImpl
// 
// 3. Add Providers Here:
//    ```dart
//    final favoriteLocalDataSourceProvider = Provider<FavoriteLocalDataSource>(
//      (ref) => FavoriteLocalDataSource(ref.watch(favoritesBoxProvider)),
//    );
//    
//    final favoriteRepositoryProvider = Provider<FavoriteRepository>(
//      (ref) => FavoriteRepositoryImpl(
//        ref.watch(favoriteLocalDataSourceProvider),
//      ),
//    );
//    
//    final addFavoriteUseCaseProvider = Provider<AddFavoriteUseCase>(
//      (ref) => AddFavoriteUseCase(ref.watch(favoriteRepositoryProvider)),
//    );
//    ```
// 
// 4. Create State Provider (lib/application/providers/)
//    - FavoritesProvider: Manages favorites state
// 
// 5. Use in UI (lib/presentation/)
//    - Read favorites: ref.watch(favoritesProvider)
//    - Add favorite: ref.read(favoritesProvider.notifier).add(product)
// 
// ============================================================================
