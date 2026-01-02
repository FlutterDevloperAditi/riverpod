// ============================================================================
// Authentication Repository Implementation
// ============================================================================
// Location: lib/data/repositories/auth_repository_impl.dart
// Purpose: Implement authentication business logic
// 
// This repository handles:
// - User registration with validation
// - User login with credential verification
// - Session management (logout, current user)
// - Input sanitization and validation
// - Error handling for auth operations
// 
// Current Implementation:
// - Local storage only (for demonstration)
// - Encrypted credentials
// - No remote API calls
// 
// Students: For production apps, modify this to:
// - Call backend authentication API
// - Handle JWT tokens
// - Implement refresh token logic
// - Add OAuth/social login
// - Implement biometric authentication
// ============================================================================

import '../../../domain/entities/auth/user.dart';
import '../../../domain/repositories/auth/auth_repository.dart';
import '../../datasources/auth/auth_local_datasource.dart';

/// Concrete implementation of AuthRepository interface.
///
/// This class implements the authentication contract defined in the
/// domain layer, providing actual implementation using local storage.
/// 
/// Architecture Benefits:
/// - Domain layer defines WHAT auth operations are needed
/// - This class defines HOW they are implemented
/// - Easy to swap implementation (local <-> remote API)
/// - Testable with mock data sources
/// 
/// Current Flow (Local Auth):
/// 1. User registers -> credentials stored locally
/// 2. User logs in -> credentials verified locally
/// 3. Session persisted in local storage
/// 
/// Production Flow (Remote API):
/// 1. User registers -> POST /api/auth/register
/// 2. Receive user data + token
/// 3. Store token locally
/// 4. User logs in -> POST /api/auth/login
/// 5. Receive new token
/// 6. Use token for authenticated API calls
class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _local;

  /// Creates an auth repository with the given local data source.
  /// 
  /// Students: For remote API auth, inject an AuthRemoteDataSource too:
  /// ```dart
  /// AuthRepositoryImpl(this._local, this._remote);
  /// ```
  AuthRepositoryImpl(this._local);

  /// Registers a new user account.
  /// 
  /// Validation Rules:
  /// - Name: Required, non-empty after trimming
  /// - Email: Required, valid email format
  /// - Password: Required, minimum 6 characters
  /// 
  /// Process:
  /// 1. Trim all inputs (remove whitespace)
  /// 2. Validate inputs against rules
  /// 3. Create User entity with unique ID
  /// 4. Store encrypted credentials
  /// 5. Return User entity
  /// 
  /// Parameters:
  /// - [name]: User's full name
  /// - [email]: User's email (unique identifier)
  /// - [password]: User's password (will be encrypted)
  /// 
  /// Returns: User entity on success
  /// Throws: Exception with user-friendly error message on failure
  /// 
  /// Students: For remote API:
  /// ```dart
  /// final response = await _remote.register(name, email, password);
  /// final user = User.fromJson(response['user']);
  /// await _local.persistLoginState(response['token'], user);
  /// return user;
  /// ```
  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    // STEP 1: Sanitize inputs by trimming whitespace
    // This prevents " test@example.com " from being different than "test@example.com"
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();

    // Email validation regex
    // Validates standard email format: username@domain.tld
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    // STEP 2: Validate all inputs
    // Students: Consider extracting to a Validator class for reusability
    
    // Validate name
    if (trimmedName.isEmpty) {
      throw Exception('Name is required');
    }

    // Validate email presence
    if (trimmedEmail.isEmpty) {
      throw Exception('Email is required');
    }

    // Validate email format
    if (!emailRegex.hasMatch(trimmedEmail)) {
      throw Exception('Please enter a valid email address');
    }

    // Validate password presence
    if (trimmedPassword.isEmpty) {
      throw Exception('Password is required');
    }

    // Validate password strength
    // Students: Add more rules:
    // - Must contain uppercase letter
    // - Must contain number
    // - Must contain special character
    if (trimmedPassword.length < 6) {
      throw Exception('Password must be at least 6 characters');
    }

    // STEP 3: Create User entity
    // Generate unique ID using timestamp (simple approach)
    // Students: For production, use UUID or let backend generate ID
    final user = User(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: trimmedName,
      email: trimmedEmail,
    );

    try {
      // STEP 4: Store user credentials (encrypted)
      // This will throw if email already exists
      await _local.registerUser(
        email: trimmedEmail,
        password: trimmedPassword,
        userJson: {'id': user.id, 'name': user.name, 'email': user.email},
      );
    } catch (e) {
      // Wrap and rethrow with context
      // This helps UI layer display appropriate error
      throw Exception('Registration failed: $e');
    }

    // STEP 5: Return created user
    // Note: We don't auto-login after registration
    // User must explicitly login after registering
    return user;
  }

  /// Authenticates user with email and password.
  /// 
  /// Validation Rules:
  /// - Email: Required, valid format
  /// - Password: Required, minimum 6 characters
  /// 
  /// Process:
  /// 1. Trim and validate inputs
  /// 2. Verify credentials against stored data
  /// 3. Create User entity from stored data
  /// 4. Persist login session
  /// 5. Return authenticated User
  /// 
  /// Parameters:
  /// - [email]: User's email
  /// - [password]: User's password
  /// 
  /// Returns: User entity on successful authentication
  /// Throws: Exception with error message on failure
  /// 
  /// Students: For remote API:
  /// ```dart
  /// final response = await _remote.login(email, password);
  /// final token = response['token'];
  /// final user = User.fromJson(response['user']);
  /// await _local.persistLoginState(token, user);
  /// return user;
  /// ```
  @override
  Future<User> login({required String email, required String password}) async {
    // STEP 1: Sanitize inputs
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();

    // Email validation regex
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    // STEP 2: Validate inputs
    // All errors are prefixed with "Invalid credentials" to avoid
    // revealing whether email exists (security best practice)
    
    if (trimmedEmail.isEmpty) {
      throw Exception('Invalid credentials: Email is required');
    }

    if (!emailRegex.hasMatch(trimmedEmail)) {
      throw Exception(
        'Invalid credentials: Please enter a valid email address',
      );
    }

    if (trimmedPassword.isEmpty) {
      throw Exception('Invalid credentials: Password is required');
    }

    if (trimmedPassword.length < 6) {
      throw Exception(
        'Invalid credentials: Password must be at least 6 characters',
      );
    }

    // STEP 3: Verify credentials
    // This returns user data if credentials match, null otherwise
    final userJson = await _local.verifyCredentials(
      email: trimmedEmail,
      password: trimmedPassword,
    );

    // Authentication failed
    if (userJson == null) {
      throw Exception('Invalid credentials: Email or password is incorrect');
    }

    // STEP 4: Create User entity from stored data
    final user = User(
      id: userJson['id'] as String,
      name: userJson['name'] as String,
      email: userJson['email'] as String,
    );

    try {
      // STEP 5: Persist login session
      // This marks user as logged in and stores their data
      await _local.persistLoginState(
        userJson: {'id': user.id, 'name': user.name, 'email': user.email},
      );
    } catch (e) {
      throw Exception('Failed to save login state: $e');
    }

    // STEP 6: Return authenticated user
    return user;
  }

  /// Logs out current user by clearing session data.
  /// 
  /// Process:
  /// 1. Clear encrypted user data
  /// 2. Set login flag to false
  /// 3. (Optional) Clear cached data
  /// 
  /// Students: For remote API:
  /// ```dart
  /// await _remote.logout(); // Invalidate token on server
  /// await _local.clear(); // Clear local data
  /// ```
  @override
  Future<void> logout() {
    return _local.clear();
  }

  /// Retrieves currently logged in user.
  /// 
  /// Returns:
  /// - User entity if session is valid
  /// - null if not logged in or session expired
  /// 
  /// This method handles data corruption gracefully:
  /// 1. Attempts to read and decrypt user data
  /// 2. Validates required fields exist
  /// 3. Clears corrupted data if invalid
  /// 4. Returns null to trigger re-login
  /// 
  /// Students: For remote API with JWT:
  /// ```dart
  /// final token = await _local.getToken();
  /// if (token == null) return null;
  /// try {
  ///   final user = await _remote.getCurrentUser(token);
  ///   return user;
  /// } catch (e) {
  ///   await _local.clear(); // Token expired or invalid
  ///   return null;
  /// }
  /// ```
  @override
  Future<User?> getCurrentUser() async {
    try {
      // Read encrypted user data from storage
      final json = await _local.readUser();
      if (json == null) return null;

      // Validate data integrity
      // Ensure all required fields are present
      if (!json.containsKey('id') ||
          !json.containsKey('name') ||
          !json.containsKey('email')) {
        // Data is corrupted - clear it
        await _local.clear();
        return null;
      }

      // Create and return User entity
      return User(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
      );
    } catch (e) {
      // Handle any errors (decryption failure, type casting, etc.)
      // Clear corrupted data and return null
      // This prevents app from crashing or getting stuck
      try {
        await _local.clear();
      } catch (_) {
        // Ignore cleanup errors - not critical
      }
      return null;
    }
  }

  /// Checks if user is currently logged in.
  /// 
  /// Returns: true if logged in, false otherwise
  /// 
  /// Note: This is a lightweight check that doesn't decrypt user data.
  /// Use getCurrentUser() for full session validation.
  /// 
  /// Students: This is useful for quick auth checks in routing/guards
  @override
  Future<bool> isLoggedIn() {
    return _local.isLoggedIn();
  }
}
