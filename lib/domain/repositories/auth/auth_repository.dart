import '../../entities/auth/user.dart';

/// Contract for authentication-related operations.
///
/// Implementations live in the data layer and can rely on remote and/or local
/// data sources, but the domain layer stays platform independent.
abstract class AuthRepository {
  Future<User> register({
    required String name,
    required String email,
    required String password,
  });

  Future<User> login({required String email, required String password});

  Future<void> logout();

  Future<User?> getCurrentUser();

  Future<bool> isLoggedIn();
}
