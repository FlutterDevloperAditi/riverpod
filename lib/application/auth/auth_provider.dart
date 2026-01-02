import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/auth/user.dart';
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/register_usecase.dart';
import '../di/di_providers.dart';
import '../core/loader_provider.dart';

/// Holds authentication state for the app and coordinates login/logout flows.
class AuthState {
  final User? user;
  final bool isLoading;

  const AuthState({this.user, this.isLoading = false});

  AuthState copyWith({User? user, bool? isLoading}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  bool get isAuthenticated => user != null;
}

class AuthNotifier extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.getCurrentUser();
      return AuthState(user: user, isLoading: false);
    } catch (e) {
      // If initialization fails, return unauthenticated state
      // This ensures the app can proceed to login screen
      return const AuthState(user: null, isLoading: false);
    }
  }

  Future<void> login(String email, String password) async {
    final loader = ref.read(loaderProvider.notifier);
    loader.show();

    try {
      // Set loading state
      state = const AsyncData(AuthState(isLoading: true));

      final usecase = ref.read(loginUseCaseProvider);
      final user = await usecase(LoginParams(email: email, password: password));

      // Success - update state with authenticated user
      // This will trigger the listener in the login screen
      state = AsyncData(AuthState(user: user, isLoading: false));
    } catch (e, st) {
      // On error, set error state
      // The UI layer listener will handle showing the error message
      state = AsyncError(e, st);

      // Rethrow so the calling code can also handle it if needed
      rethrow;
    } finally {
      loader.hide();
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final loader = ref.read(loaderProvider.notifier);
    loader.show();

    try {
      // Set loading state
      state = const AsyncData(AuthState(isLoading: true));

      final usecase = ref.read(registerUseCaseProvider);
      final user = await usecase(
        RegisterParams(name: name, email: email, password: password),
      );

      // Registration successful - but don't auto-login
      // User needs to login separately
      state = AsyncData(AuthState(user: null, isLoading: false));
    } catch (e, st) {
      // On error, set error state
      state = AsyncError(e, st);
      rethrow;
    } finally {
      loader.hide();
    }
  }

  Future<void> logout() async {
    final loader = ref.read(loaderProvider.notifier);
    loader.show();
    try {
      await ref.read(authRepositoryProvider).logout();
      state = const AsyncData(AuthState(user: null, isLoading: false));
    } finally {
      loader.hide();
    }
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
