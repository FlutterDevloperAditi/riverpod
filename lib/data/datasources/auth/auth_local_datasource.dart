// ============================================================================
// Authentication Local Data Source
// ============================================================================
// Location: lib/data/datasources/local/auth_local_datasource.dart
// Purpose: Manage user authentication data in local storage
// 
// This data source handles:
// - User registration (storing encrypted credentials)
// - Login verification (checking encrypted passwords)
// - Session management (persisting login state)
// - Secure data encryption/decryption
// 
// Security Features:
// - All user data is encrypted using AES-256
// - Passwords are never stored in plain text
// - Automatic corruption handling
// 
// Students: This file demonstrates:
// - How to handle user authentication locally
// - Encryption best practices
// - Error handling for data corruption
// - How to modify for remote authentication (with API)
// ============================================================================

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/app_keys.dart';
import '../../../core/encryption/encryption_service.dart';

/// Local data source for managing authentication and user data.
///
/// This class is responsible for:
/// 1. Storing encrypted user credentials during registration
/// 2. Verifying credentials during login
/// 3. Persisting user session state
/// 4. Managing logout and data cleanup
/// 
/// Architecture Note: This is part of the Data Layer.
/// It knows about:
/// - Storage layer (FlutterSecureStorage)
/// - Encryption service
/// - Storage keys (AppKeys)
/// 
/// It does NOT know about:
/// - Domain entities (User)
/// - UI layer (screens)
/// - Application layer (providers)
class AuthLocalDataSource {
  final FlutterSecureStorage _storage;
  final EncryptionService _encryptionService;

  /// Creates an auth local data source.
  /// 
  /// Parameters:
  /// - [storage]: FlutterSecureStorage for persistent storage
  /// - [encryptionService]: Service for encrypting/decrypting data
  AuthLocalDataSource({
    required FlutterSecureStorage storage,
    required EncryptionService encryptionService,
  })  : _storage = storage,
        _encryptionService = encryptionService;

  /// Persists user login state after successful authentication.
  /// 
  /// This method:
  /// 1. Encrypts user data (id, name, email)
  /// 2. Stores encrypted data in secure storage
  /// 3. Sets login flag to true
  Future<void> persistLoginState({
    required Map<String, dynamic> userJson,
  }) async {
    // Encrypt user data before storing
    final encrypted = _encryptionService.encryptJson(userJson);
    
    // Store encrypted user data
    await _storage.write(key: AppKeys.storageKeyEncryptedUser, value: encrypted);
    
    // Set login flag for quick auth checks
    await _storage.write(key: AppKeys.storageKeyIsLoggedIn, value: 'true');
  }

  /// Reads and decrypts stored user data.
  /// 
  /// Returns:
  /// - User data map if exists and valid
  /// - null if no data or decryption fails
  Future<Map<String, dynamic>?> readUser() async {
    try {
      // Retrieve encrypted user data
      final encrypted = await _storage.read(key: AppKeys.storageKeyEncryptedUser);
      if (encrypted == null) return null;

      // Decrypt and return user data
      return _encryptionService.decryptJson(encrypted);
    } catch (e) {
      // Decryption failed - data is corrupted or key changed
      // Clear corrupted data
      try {
        await _storage.delete(key: AppKeys.storageKeyEncryptedUser);
        await _storage.write(key: AppKeys.storageKeyIsLoggedIn, value: 'false');
      } catch (_) {
        // Ignore cleanup errors
      }
      return null;
    }
  }

  /// Clears all authentication data (logout).
  /// 
  /// This method:
  /// 1. Removes encrypted user data
  /// 2. Sets login flag to false
  Future<void> clear() async {
    await _storage.delete(key: AppKeys.storageKeyEncryptedUser);
    await _storage.write(key: AppKeys.storageKeyIsLoggedIn, value: 'false');
  }

  /// Checks if user is currently logged in.
  /// 
  /// Returns: true if logged in, false otherwise
  Future<bool> isLoggedIn() async {
    final value = await _storage.read(key: AppKeys.storageKeyIsLoggedIn);
    return value == 'true';
  }

  /// Registers a new user by storing encrypted credentials.
  /// 
  /// Registration Process:
  /// 1. Check if email already exists
  /// 2. Encrypt password and user data
  /// 3. Store in registered users map
  /// 4. Persist encrypted map to storage
  Future<void> registerUser({
    required String email,
    required String password,
    required Map<String, dynamic> userJson,
  }) async {
    // Retrieve all registered users
    final registeredUsers = await getRegisteredUsers();

    // Prevent duplicate registrations
    if (registeredUsers.containsKey(email)) {
      throw Exception('User with this email already exists');
    }

    // Encrypt password separately (for verification during login)
    final encryptedPassword = _encryptionService.encryptString(password);
    
    // Encrypt user data (id, name, email)
    final encryptedUserData = _encryptionService.encryptJson(userJson);

    // Store user entry with encrypted credentials
    registeredUsers[email] = {
      'password': encryptedPassword,
      'userData': encryptedUserData,
    };

    // Encrypt entire users map before storing
    final encryptedUsersMap = _encryptionService.encryptJson(registeredUsers);
    await _storage.write(
      key: AppKeys.storageKeyRegisteredUsers,
      value: encryptedUsersMap,
    );
  }

  /// Retrieves all registered users.
  /// 
  /// Returns: Map of email -> {password, userData}
  /// Returns empty map if no users or decryption fails
  Future<Map<String, dynamic>> getRegisteredUsers() async {
    try {
      final encrypted = await _storage.read(key: AppKeys.storageKeyRegisteredUsers);
      if (encrypted == null) return {};
      return _encryptionService.decryptJson(encrypted);
    } catch (e) {
      // Return empty map if decryption fails
      return {};
    }
  }

  /// Verifies login credentials against registered users.
  /// 
  /// Login Process:
  /// 1. Retrieve all registered users
  /// 2. Find user by email
  /// 3. Decrypt stored password
  /// 4. Compare with provided password
  /// 5. Return user data if match
  Future<Map<String, dynamic>?> verifyCredentials({
    required String email,
    required String password,
  }) async {
    // Get all registered users from storage
    final registeredUsers = await getRegisteredUsers();

    // Check if email exists
    if (!registeredUsers.containsKey(email)) {
      return null; // User not found
    }

    // Retrieve user entry
    final userEntry = registeredUsers[email];
    if (userEntry is! Map) return null; // Safety check for data integrity

    // Convert to typed map
    final userData = Map<String, dynamic>.from(userEntry);

    // Validate data structure
    if (!userData.containsKey('password') ||
        !userData.containsKey('userData')) {
      return null; // Invalid data structure - corrupted
    }

    // Get encrypted password
    final encryptedPassword = userData['password'] as String;

    try {
      // Decrypt stored password
      final storedPassword = _encryptionService.decryptString(
        encryptedPassword,
      );

      // Compare passwords (plain text comparison)
      if (storedPassword != password) {
        return null; // Password mismatch - authentication failed
      }

      // Authentication successful - decrypt and return user data
      final encryptedUserData = userData['userData'] as String;
      return _encryptionService.decryptJson(encryptedUserData);
    } catch (e) {
      // Decryption failed - corrupted data or wrong key
      return null;
    }
  }
}
