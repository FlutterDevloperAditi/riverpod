/// Application-wide constant keys used for storage, encryption and other
/// configuration values.
///
/// Keeping them centralized avoids magic strings across the codebase.
class AppKeys {
  static const String hiveBoxApp = 'app_box';
  static const String hiveBoxProductsCache = 'products_cache_box';

  static const String storageKeyIsLoggedIn = 'is_logged_in';
  static const String storageKeyEncryptedUser = 'encrypted_user';
  static const String storageKeyRegisteredUsers = 'registered_users';

  static const String storageKeyThemeMode = 'theme_mode';
  static const String storageKeyLocale = 'locale';

  static const String storageKeyProductPagePrefix = 'product_page_';
}


