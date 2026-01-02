# Student Guide: Flutter Clean Architecture POC

Welcome! This project demonstrates a production-ready Flutter application built with Clean Architecture principles. This guide will help you understand the codebase and make modifications.

## 🎯 What You'll Learn

1. **Clean Architecture**: How to structure large Flutter apps
2. **State Management**: Riverpod for reactive state management
3. **API Integration**: HTTP calls with proper error handling
4. **Local Storage**: Hive and SharedPreferences
5. **Security**: Encryption of sensitive data
6. **Pagination**: Infinite scroll implementation
7. **Offline Support**: Caching strategies

## 📚 Project Structure

```
lib/
├── main.dart                          # App entry point - START HERE
│
├── core/                              # Shared utilities
│   ├── constants/app_keys.dart       # Storage keys - add your keys here
│   ├── encryption/                    # AES-256 encryption
│   ├── error/failures.dart           # Error types
│   ├── network/api_client.dart       # HTTP client - configure API here
│   └── utils/validators.dart         # Input validation
│
├── domain/                            # Business Logic (Pure Dart)
│   ├── entities/                     # User, Product - add new entities
│   │   ├── user.dart
│   │   └── product.dart
│   ├── repositories/                 # Contracts - define what you need
│   │   ├── auth_repository.dart
│   │   └── product_repository.dart
│   └── usecases/                     # Business operations
│       ├── login_usecase.dart
│       ├── register_usecase.dart
│       └── get_products_page_usecase.dart
│
├── data/                              # Data Management
│   ├── datasources/
│   │   ├── local/                    # Hive, SharedPreferences
│   │   │   ├── auth_local_datasource.dart
│   │   │   └── product_local_datasource.dart
│   │   └── remote/                   # API calls
│   │       └── product_remote_datasource.dart
│   ├── models/                       # JSON models
│   │   └── product_model.dart
│   └── repositories/                 # Implementations
│       ├── auth_repository_impl.dart
│       └── product_repository_impl.dart
│
├── application/                       # State Management
│   ├── providers/
│   │   ├── di_providers.dart         # Dependency injection - wire things here
│   │   ├── auth_provider.dart        # Auth state
│   │   ├── product_pagination_provider.dart
│   │   ├── theme_provider.dart
│   │   ├── locale_provider.dart
│   │   ├── network_status_provider.dart
│   │   └── loader_provider.dart
│   └── routing/app_router.dart       # Navigation

└── presentation/                      # UI Layer
    ├── screens/                      # Full-screen pages
    │   ├── splash_screen.dart
    │   ├── login_screen.dart
    │   ├── register_screen.dart
    │   └── home_screen.dart
    ├── widgets/                      # Reusable components
    │   ├── product_card.dart
    │   └── global_loader_overlay.dart
    ├── theme/app_theme.dart          # Material 3 theme
    └── localization/                 # Multi-language support
```

## 🔍 Understanding Clean Architecture

### The 4 Layers

#### 1. **Domain Layer** (`lib/domain/`)
- **What**: Pure business logic, no dependencies
- **Contains**: Entities, Repository interfaces, Use Cases
- **Rules**: Can't import from data/application/presentation layers
- **When to modify**: Adding new business features

#### 2. **Data Layer** (`lib/data/`)
- **What**: Implements domain contracts, handles data
- **Contains**: Data sources, Models, Repository implementations
- **Depends on**: Domain layer only
- **When to modify**: Changing data sources, API integration

#### 3. **Application Layer** (`lib/application/`)
- **What**: State management, wiring
- **Contains**: Riverpod providers, routing
- **Depends on**: Domain and Data layers
- **When to modify**: Adding new providers, routing

#### 4. **Presentation Layer** (`lib/presentation/`)
- **What**: UI components
- **Contains**: Screens, widgets, theme
- **Depends on**: Application layer (via providers)
- **When to modify**: UI changes, new screens

## 🚀 Common Tasks

### Task 1: Add a New Feature (Example: Favorites)

#### Step 1: Domain Layer
```dart
// lib/domain/entities/favorite.dart
class Favorite {
  final String userId;
  final int productId;
  final DateTime timestamp;
  
  const Favorite({
    required this.userId,
    required this.productId,
    required this.timestamp,
  });
}

// lib/domain/repositories/favorite_repository.dart
abstract class FavoriteRepository {
  Future<void> addFavorite(int productId);
  Future<void> removeFavorite(int productId);
  Future<List<Favorite>> getFavorites();
}

// lib/domain/usecases/add_favorite_usecase.dart
class AddFavoriteUseCase {
  final FavoriteRepository _repository;
  
  const AddFavoriteUseCase(this._repository);
  
  Future<void> call(int productId) {
    return _repository.addFavorite(productId);
  }
}
```

#### Step 2: Data Layer
```dart
// lib/data/datasources/local/favorite_local_datasource.dart
class FavoriteLocalDataSource {
  final Box _box;
  
  FavoriteLocalDataSource(this._box);
  
  Future<void> addFavorite(int productId, String userId) async {
    final favorites = _box.get('favorites', defaultValue: <int>[]);
    if (!favorites.contains(productId)) {
      favorites.add(productId);
      await _box.put('favorites', favorites);
    }
  }
  // ... other methods
}

// lib/data/repositories/favorite_repository_impl.dart
class FavoriteRepositoryImpl implements FavoriteRepository {
  final FavoriteLocalDataSource _local;
  
  FavoriteRepositoryImpl(this._local);
  
  @override
  Future<void> addFavorite(int productId) {
    return _local.addFavorite(productId, 'current_user');
  }
  // ... implement other methods
}
```

#### Step 3: Application Layer (Providers)
```dart
// lib/application/providers/di_providers.dart
final favoriteLocalDataSourceProvider = Provider<FavoriteLocalDataSource>(
  (ref) => FavoriteLocalDataSource(ref.watch(appBoxProvider)),
);

final favoriteRepositoryProvider = Provider<FavoriteRepository>(
  (ref) => FavoriteRepositoryImpl(
    ref.watch(favoriteLocalDataSourceProvider),
  ),
);

final addFavoriteUseCaseProvider = Provider<AddFavoriteUseCase>(
  (ref) => AddFavoriteUseCase(ref.watch(favoriteRepositoryProvider)),
);

// lib/application/providers/favorites_provider.dart
class FavoritesNotifier extends StateNotifier<List<int>> {
  final FavoriteRepository _repository;
  
  FavoritesNotifier(this._repository) : super([]) {
    _loadFavorites();
  }
  
  Future<void> _loadFavorites() async {
    final favorites = await _repository.getFavorites();
    state = favorites.map((f) => f.productId).toList();
  }
  
  Future<void> addFavorite(int productId) async {
    await _repository.addFavorite(productId);
    state = [...state, productId];
  }
  
  Future<void> removeFavorite(int productId) async {
    await _repository.removeFavorite(productId);
    state = state.where((id) => id != productId).toList();
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<int>>(
  (ref) => FavoritesNotifier(ref.watch(favoriteRepositoryProvider)),
);
```

#### Step 4: Presentation Layer (UI)
```dart
// lib/presentation/widgets/product_card.dart - Add favorite button
class ProductCard extends ConsumerWidget {
  final Product product;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.contains(product.id);
    
    return Card(
      child: Row(
        children: [
          // ... existing product info
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : null,
            ),
            onPressed: () {
              if (isFavorite) {
                ref.read(favoritesProvider.notifier).removeFavorite(product.id);
              } else {
                ref.read(favoritesProvider.notifier).addFavorite(product.id);
              }
            },
          ),
        ],
      ),
    );
  }
}
```

### Task 2: Change to Remote Authentication

Currently, authentication is local (for demo). To use a real API:

#### Step 1: Create Remote Data Source
```dart
// lib/data/datasources/remote/auth_remote_datasource.dart
class AuthRemoteDataSource {
  final ApiClient _client;
  
  AuthRemoteDataSource(this._client);
  
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _client.dio.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
    });
    
    return response.data;
  }
  
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    
    return response.data; // Should contain: {user: {...}, token: '...'}
  }
}
```

#### Step 2: Update Repository Implementation
```dart
// lib/data/repositories/auth_repository_impl.dart
class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _local;
  final AuthRemoteDataSource _remote; // Add this
  
  AuthRepositoryImpl(this._local, this._remote); // Update constructor
  
  @override
  Future<User> login({required String email, required String password}) async {
    // Call API instead of local verification
    final response = await _remote.login(email: email, password: password);
    
    // Extract data from API response
    final userJson = response['user'] as Map<String, dynamic>;
    final token = response['token'] as String;
    
    final user = User(
      id: userJson['id'],
      name: userJson['name'],
      email: userJson['email'],
    );
    
    // Store token and user data locally
    await _local.persistLoginState(
      token: token,
      userJson: userJson,
    );
    
    return user;
  }
  
  // Similar changes for register()
}
```

#### Step 3: Update DI Providers
```dart
// lib/application/providers/di_providers.dart

// Add remote data source provider
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSource(ref.watch(apiClientProvider)),
);

// Update repository provider to inject remote source
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    ref.watch(authLocalDataSourceProvider),
    ref.watch(authRemoteDataSourceProvider), // Add this
  ),
);
```

#### Step 4: Add Token to API Requests
```dart
// lib/core/network/api_client.dart
class ApiClient {
  final Dio _dio;
  final String? _token;
  
  ApiClient({Dio? dio, String? token}) 
      : _dio = dio ?? Dio(), 
        _token = token {
    _dio.options.baseUrl = 'https://your-api.com';
    
    // Add auth interceptor
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        return handler.next(options);
      },
    ));
  }
}

// Update provider to include token
final apiClientProvider = Provider<ApiClient>((ref) {
  final authState = ref.watch(authProvider);
  final token = authState.valueOrNull?.token; // Assuming token is in state
  return ApiClient(token: token);
});
```

### Task 3: Add Search to Products

#### Step 1: Update Remote Data Source
```dart
// lib/data/datasources/remote/product_remote_datasource.dart
class ProductRemoteDataSource {
  // ... existing code
  
  Future<List<ProductModel>> searchProducts(String query) async {
    final response = await _client.dio.get('/products/search', 
      queryParameters: {'q': query});
    
    final data = response.data as Map<String, dynamic>;
    final List<dynamic> productsJson = data['products'];
    return productsJson.map((e) => ProductModel.fromJson(e)).toList();
  }
}
```

#### Step 2: Update Repository
```dart
// lib/domain/repositories/product_repository.dart
abstract class ProductRepository {
  // ... existing methods
  Future<List<Product>> searchProducts(String query);
}

// lib/data/repositories/product_repository_impl.dart
class ProductRepositoryImpl implements ProductRepository {
  @override
  Future<List<Product>> searchProducts(String query) async {
    final models = await _remote.searchProducts(query);
    return models.map((m) => m.toEntity()).toList();
  }
}
```

#### Step 3: Create Search Use Case
```dart
// lib/domain/usecases/search_products_usecase.dart
class SearchProductsUseCase {
  final ProductRepository _repository;
  
  const SearchProductsUseCase(this._repository);
  
  Future<List<Product>> call(String query) {
    return _repository.searchProducts(query);
  }
}

// lib/application/providers/di_providers.dart
final searchProductsUseCaseProvider = Provider<SearchProductsUseCase>(
  (ref) => SearchProductsUseCase(ref.watch(productRepositoryProvider)),
);
```

#### Step 4: Create Search Provider
```dart
// lib/application/providers/product_search_provider.dart
class ProductSearchNotifier extends StateNotifier<AsyncValue<List<Product>>> {
  final SearchProductsUseCase _useCase;
  
  ProductSearchNotifier(this._useCase) : super(const AsyncValue.data([]));
  
  Future<void> search(String query) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _useCase(query));
  }
  
  void clear() {
    state = const AsyncValue.data([]);
  }
}

final productSearchProvider = 
    StateNotifierProvider<ProductSearchNotifier, AsyncValue<List<Product>>>(
  (ref) => ProductSearchNotifier(ref.watch(searchProductsUseCaseProvider)),
);
```

#### Step 5: Add Search UI
```dart
// lib/presentation/screens/home_screen.dart
class HomeScreen extends ConsumerStatefulWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchResults = ref.watch(productSearchProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          decoration: InputDecoration(hintText: 'Search products...'),
          onChanged: (query) {
            if (query.isEmpty) {
              ref.read(productSearchProvider.notifier).clear();
            } else {
              ref.read(productSearchProvider.notifier).search(query);
            }
          },
        ),
      ),
      body: searchResults.when(
        data: (products) => products.isEmpty 
            ? _buildProductList() // Show normal list
            : _buildSearchResults(products),
        loading: () => CircularProgressIndicator(),
        error: (e, _) => Text('Search error: $e'),
      ),
    );
  }
}
```

## 🎨 Changing the Theme

```dart
// lib/presentation/theme/app_theme.dart
class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue, // Change this color
        brightness: Brightness.light,
      ),
      // Customize more...
    );
  }
}
```

## 🌍 Adding a New Language

```dart
// 1. Add to supported locales
// lib/presentation/localization/app_localizations.dart
static const supportedLocales = [
  Locale('en'),
  Locale('hi'),
  Locale('fr'),
  Locale('es'),
  Locale('de'),
  Locale('ja'), // Add Japanese
];

// 2. Create localization file
// lib/presentation/localization/app_localizations_ja.dart
class AppLocalizationsJa extends AppLocalizations {
  @override
  String get loginTitle => 'ログイン';
  // ... translate all strings
}

// 3. Register in app_localizations.dart
static AppLocalizations of(BuildContext context) {
  return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
}

static const LocalizationsDelegate<AppLocalizations> delegate =
    _AppLocalizationsDelegate();

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  @override
  Future<AppLocalizations> load(Locale locale) async {
    switch (locale.languageCode) {
      case 'ja':
        return AppLocalizationsJa();
      // ... other cases
    }
  }
  // ... other methods
}
```

## 🔧 Debugging Tips

### 1. Check Provider State
```dart
// Add logging to see state changes
ref.listen(authProvider, (prev, next) {
  print('Auth state changed: ${next.value}');
});
```

### 2. Network Logging
The API client already logs all requests/responses. Check console for:
- 🌐 REQUEST - outgoing
- ✅ RESPONSE - successful
- ❌ ERROR - failed

### 3. Check Local Storage
```dart
// View SharedPreferences data
final prefs = await SharedPreferences.getInstance();
print(prefs.getKeys());
print(prefs.getString('encrypted_user'));

// View Hive data
final box = Hive.box('app_box');
print(box.keys);
print(box.get('theme_mode'));
```

## 📖 Best Practices

1. **Always validate inputs** in repository layer
2. **Handle all error cases** with try-catch
3. **Keep entities simple** - no business logic
4. **Use const constructors** where possible
5. **Comment complex logic** to help others
6. **Write use cases** for reusable operations
7. **Test in isolation** - mock dependencies

## 🚀 Next Steps

1. **Explore the code** - Read through each file
2. **Try modifications** - Change colors, text, add features
3. **Break something** - See how errors are handled
4. **Add your feature** - Follow the guide above
5. **Ask questions** - Comments explain why, not just what

## 📚 Additional Resources

- [Flutter Clean Architecture](https://resocoder.com/2019/08/27/flutter-tdd-clean-architecture-course-1-explanation-project-structure/)
- [Riverpod Documentation](https://riverpod.dev/)
- [Go Router Guide](https://pub.dev/packages/go_router)
- [Hive Documentation](https://docs.hivedb.dev/)

## 💡 Key Takeaways

- **Separation of Concerns**: Each layer has one job
- **Dependency Inversion**: High-level modules don't depend on low-level
- **Testability**: Inject dependencies, use interfaces
- **Maintainability**: Change implementation without affecting others
- **Scalability**: Add features without breaking existing code

---

**Happy Coding! 🎉**

Remember: The best way to learn is by doing. Don't be afraid to experiment!
