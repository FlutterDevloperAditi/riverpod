import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/product/home_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../auth/auth_provider.dart';

/// go_router configuration with auth-based route guarding.
/// 
/// Architecture Note: The router provider watches authProvider, so when auth state
/// changes (login/logout), the router rebuilds and redirect logic runs automatically.
/// This ensures proper route guarding without needing refreshListenable.
final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isSplash = state.matchedLocation == '/';
      final isAuth = auth.valueOrNull?.isAuthenticated ?? false;

      // Allow splash screen to load
      if (isSplash) return null;

      // Redirect to login if not authenticated (except for register screen)
      if (!isAuth && 
          state.matchedLocation != '/login' && 
          state.matchedLocation != '/register') {
        return '/login';
      }

      // Redirect to home if authenticated and trying to access login/register
      if (isAuth && 
          (state.matchedLocation == '/login' || 
           state.matchedLocation == '/register')) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
    ],
  );
});


