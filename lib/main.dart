// ============================================================================
// Main Entry Point
// ============================================================================
// This is the main entry point of the application following Clean Architecture.
// 
// Location: lib/main.dart
// Purpose: Initialize app dependencies and run the Flutter application
// 
// Architecture Layers:
// - Domain Layer: Business logic and entities (lib/domain/)
// - Data Layer: Repositories and data sources (lib/data/)
// - Application Layer: State management and routing (lib/application/)
// - Presentation Layer: UI screens and widgets (lib/presentation/)
// 
// Key Dependencies:
// - flutter_riverpod: State management
// - go_router: Navigation/routing
// - hive: Local storage for caching
// - shared_preferences: User preferences storage
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:poc/core/localization/app_localizations.dart';
import 'application/core/locale_provider.dart';
import 'application/core/theme_provider.dart';
import 'application/routing/app_router.dart';
import 'core/constants/app_keys.dart';
import 'core/theme/app_theme.dart';
import 'shared/widgets/global_loader_overlay.dart';

/// Main entry point for the application.
/// 
/// This function performs the following initialization steps:
/// 1. Ensures Flutter bindings are initialized
/// 2. Initializes Hive database for local storage
/// 3. Opens Hive boxes for app settings and product caching
/// 4. Runs the app with ProviderScope for state management
/// 
/// Students: You can modify initialization logic here if you need to:
/// - Add new Hive boxes for additional caching
/// - Initialize other services (e.g., Firebase, analytics)
/// - Configure app-wide settings
Future<void> main() async {
  // Ensure Flutter is ready before async operations
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for local database storage
  // Location: Uses device's application documents directory
  await Hive.initFlutter();
  
  // Open Hive box for app-level settings (theme, locale, etc.)
  // Students: Add new boxes here if you need additional local storage
  await Hive.openBox(AppKeys.hiveBoxApp);
  
  // Open Hive box for caching product data from API
  // This allows offline access to previously loaded products
  await Hive.openBox(AppKeys.hiveBoxProductsCache);

  // Run the app with Riverpod's ProviderScope
  // This makes all providers available throughout the app
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

/// Root widget of the application.
/// 
/// This widget sets up:
/// - Material Design 3 theme (light & dark modes)
/// - Go Router for navigation
/// - Localization support (EN, HI, FR, ES, DE)
/// - Global loader overlay for async operations
/// 
/// Students: Modify this widget to:
/// - Change app title
/// - Add custom theme configurations
/// - Add more supported locales
/// - Customize the global loader appearance
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch providers for reactive rebuilds
    // When theme/locale/auth changes, this widget rebuilds
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      // Disable debug banner in release mode
      debugShowCheckedModeBanner: false,
      
      // App title shown in task switcher
      // Students: Change this to your app name
      title: 'NeoShop',
      
      // Go Router configuration with auth-based navigation
      // Location: lib/application/routing/app_router.dart
      routerConfig: router,
      
      // Material 3 themes for light and dark modes
      // Location: lib/presentation/theme/app_theme.dart
      // Students: Modify AppTheme to customize colors and styles
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      
      // Current locale for internationalization
      // Students: Add more locales in app_localizations files
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      
      // Global loader overlay wrapper
      // Shows loading indicator during async operations
      // Location: lib/presentation/widgets/global_loader_overlay.dart
      builder: (context, child) {
        return GlobalLoaderOverlay(child: child ?? const SizedBox.shrink());
      },
    );
  }
}
