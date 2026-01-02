import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../application/auth/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

/// Splash screen that checks authentication state and navigates accordingly.
///
/// Architecture Note: This screen listens to authProvider and navigates based on
/// authentication status. If auth check fails, it defaults to login screen.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    // Trigger auth check immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthAndNavigate();
    });
  }

  void _checkAuthAndNavigate() {
    if (_hasNavigated) return;

    final auth = ref.read(authProvider);
    
    // If auth is still loading, wait a bit and check again
    if (!auth.hasValue && !auth.hasError) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) _checkAuthAndNavigate();
      });
      return;
    }

    // Navigate based on auth state
    final isAuth = auth.valueOrNull?.isAuthenticated ?? false;
    if (mounted) {
      _hasNavigated = true;
      context.go(isAuth ? '/home' : '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to auth changes
    ref.listen(authProvider, (prev, next) {
      if (_hasNavigated) return;
      
      // Wait for auth to complete (either success or error)
      if (next.hasValue || next.hasError) {
        final isAuth = next.valueOrNull?.isAuthenticated ?? false;
        if (mounted && !_hasNavigated) {
          _hasNavigated = true;
          context.go(isAuth ? '/home' : '/login');
        }
      }
    });

    return Scaffold(
      backgroundColor: AppTheme.light().colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
            SizedBox(height: 16),
            Text(
              'NeoShop',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


