import 'dart:convert';

import 'package:encrypt/encrypt.dart' as encrypt;

/// Centralized AES encryption/decryption service.
///
/// All sensitive data must be passed through this service before persisting to
/// disk. This file lives in the core layer so it can be reused by any data
/// sources without depending on Flutter.
class EncryptionService {
  final encrypt.Key _key;
  final encrypt.IV _iv;

  EncryptionService._(this._key, this._iv);

  /// Factory to create a default AES-256 CBC encryption service.
  ///
  /// In a real production app the key/iv would be derived from a secure source
  /// (e.g. platform keystore). For this PoC we keep them static but isolated.
  factory EncryptionService.defaultInstance() {
    final key = encrypt.Key.fromUtf8(
      '32charslongsecretkeyforaes256!!!', // 32 chars
    );
    final iv = encrypt.IV.fromUtf8('16charslongiv!!!'); // 16 chars
    return EncryptionService._(key, iv);
  }

  String encryptString(String plainText) {
    final encrypter = encrypt.Encrypter(encrypt.AES(_key));
    final encrypted = encrypter.encrypt(plainText, iv: _iv);
    return encrypted.base64;
  }

  String decryptString(String cipherText) {
    final encrypter = encrypt.Encrypter(encrypt.AES(_key));
    final encrypted = encrypt.Encrypted.fromBase64(cipherText);
    return encrypter.decrypt(encrypted, iv: _iv);
  }

  /// Utility helpers for encoding/decoding arbitrary JSON-serializable objects.
  String encryptJson(Map<String, dynamic> json) {
    try {
      return encryptString(jsonEncode(json));
    } catch (e) {
      throw Exception('Encryption failed: $e');
    }
  }

  Map<String, dynamic> decryptJson(String cipherText) {
    try {
      final jsonStr = decryptString(cipherText);
      return jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Decryption failed: $e');
    }
  }
}
