import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/constants/app_constants.dart';
import '../core/errors/exceptions.dart';

/// Service for securely storing sensitive data
class SecureStorageService {
  final FlutterSecureStorage _secureStorage;

  // Android options for secure storage
  static const AndroidOptions _androidOptions = AndroidOptions(
    encryptedSharedPreferences: true,
    keyCipherAlgorithm: KeyCipherAlgorithm.RSA_ECB_PKCS1Padding,
    storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
  );

  // iOS options for secure storage
  static const IOSOptions _iosOptions = IOSOptions(
    accountName: 'mefs_secure_storage',
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  SecureStorageService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: _androidOptions,
              iOptions: _iosOptions,
            );

  /// Save credentials securely
  Future<void> saveCredentials({
    required String username,
    required String password,
    String? serverUrl,
  }) async {
    try {
      await Future.wait([
        _secureStorage.write(
          key: AppConstants.storageKeyUsername,
          value: username,
        ),
        _secureStorage.write(
          key: AppConstants.storageKeyPassword,
          value: password,
        ),
        if (serverUrl != null)
          _secureStorage.write(
            key: AppConstants.storageKeyServerUrl,
            value: serverUrl,
          ),
        _secureStorage.write(
          key: AppConstants.storageKeyIsLoggedIn,
          value: 'true',
        ),
      ]);

      debugPrint('SecureStorageService: Credentials saved successfully');
    } catch (e) {
      debugPrint('SecureStorageService: Error saving credentials: $e');
      throw CacheException(
        message: 'Failed to save credentials securely',
        details: e.toString(),
      );
    }
  }

  /// Get stored credentials
  Future<Map<String, String?>> getCredentials() async {
    try {
      final results = await Future.wait([
        _secureStorage.read(key: AppConstants.storageKeyUsername),
        _secureStorage.read(key: AppConstants.storageKeyPassword),
        _secureStorage.read(key: AppConstants.storageKeyServerUrl),
        _secureStorage.read(key: AppConstants.storageKeyIsLoggedIn),
      ]);

      return {
        'username': results[0],
        'password': results[1],
        'serverUrl': results[2],
        'isLoggedIn': results[3],
      };
    } catch (e) {
      debugPrint('SecureStorageService: Error reading credentials: $e');
      throw CacheException(
        message: 'Failed to read credentials',
        details: e.toString(),
      );
    }
  }

  /// Get stored username
  Future<String?> getUsername() async {
    try {
      return await _secureStorage.read(
        key: AppConstants.storageKeyUsername,
      );
    } catch (e) {
      debugPrint('SecureStorageService: Error reading username: $e');
      return null;
    }
  }

  /// Get stored password
  Future<String?> getPassword() async {
    try {
      return await _secureStorage.read(
        key: AppConstants.storageKeyPassword,
      );
    } catch (e) {
      debugPrint('SecureStorageService: Error reading password: $e');
      return null;
    }
  }

  /// Get stored server URL
  Future<String?> getServerUrl() async {
    try {
      return await _secureStorage.read(
        key: AppConstants.storageKeyServerUrl,
      );
    } catch (e) {
      debugPrint('SecureStorageService: Error reading server URL: $e');
      return null;
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    try {
      final value = await _secureStorage.read(
        key: AppConstants.storageKeyIsLoggedIn,
      );
      return value == 'true';
    } catch (e) {
      debugPrint('SecureStorageService: Error checking login status: $e');
      return false;
    }
  }

  /// Save session information
  Future<void> saveSession({
    required int userId,
    String? sessionId,
    String? serverUrl,
  }) async {
    try {
      await Future.wait([
        _secureStorage.write(
          key: AppConstants.storageKeyUserId,
          value: userId.toString(),
        ),
        if (sessionId != null)
          _secureStorage.write(
            key: AppConstants.storageKeySessionId,
            value: sessionId,
          ),
        if (serverUrl != null)
          _secureStorage.write(
            key: AppConstants.storageKeyServerUrl,
            value: serverUrl,
          ),
      ]);

      debugPrint('SecureStorageService: Session saved successfully');
    } catch (e) {
      debugPrint('SecureStorageService: Error saving session: $e');
      throw CacheException(
        message: 'Failed to save session',
        details: e.toString(),
      );
    }
  }

  /// Get stored session information
  Future<Map<String, dynamic>> getSession() async {
    try {
      final results = await Future.wait([
        _secureStorage.read(key: AppConstants.storageKeyUserId),
        _secureStorage.read(key: AppConstants.storageKeySessionId),
        _secureStorage.read(key: AppConstants.storageKeyServerUrl),
      ]);

      return {
        'userId': results[0] != null ? int.tryParse(results[0]!) : null,
        'sessionId': results[1],
        'serverUrl': results[2],
      };
    } catch (e) {
      debugPrint('SecureStorageService: Error reading session: $e');
      return {};
    }
  }

  /// Clear all stored credentials and session data
  Future<void> clearAll() async {
    try {
      await _secureStorage.deleteAll();
      debugPrint('SecureStorageService: All data cleared');
    } catch (e) {
      debugPrint('SecureStorageService: Error clearing data: $e');
      throw CacheException(
        message: 'Failed to clear stored data',
        details: e.toString(),
      );
    }
  }

  /// Clear only credentials (keep session)
  Future<void> clearCredentials() async {
    try {
      await Future.wait([
        _secureStorage.delete(key: AppConstants.storageKeyUsername),
        _secureStorage.delete(key: AppConstants.storageKeyPassword),
        _secureStorage.delete(key: AppConstants.storageKeyIsLoggedIn),
      ]);
      debugPrint('SecureStorageService: Credentials cleared');
    } catch (e) {
      debugPrint('SecureStorageService: Error clearing credentials: $e');
    }
  }

  /// Clear only session data
  Future<void> clearSession() async {
    try {
      await Future.wait([
        _secureStorage.delete(key: AppConstants.storageKeyUserId),
        _secureStorage.delete(key: AppConstants.storageKeySessionId),
        _secureStorage.delete(key: AppConstants.storageKeyServerUrl),
      ]);
      debugPrint('SecureStorageService: Session cleared');
    } catch (e) {
      debugPrint('SecureStorageService: Error clearing session: $e');
    }
  }

  /// Save custom data
  Future<void> saveData(String key, String value) async {
    try {
      await _secureStorage.write(key: key, value: value);
    } catch (e) {
      debugPrint('SecureStorageService: Error saving data: $e');
      throw CacheException(
        message: 'Failed to save data',
        details: e.toString(),
      );
    }
  }

  /// Read custom data
  Future<String?> readData(String key) async {
    try {
      return await _secureStorage.read(key: key);
    } catch (e) {
      debugPrint('SecureStorageService: Error reading data: $e');
      return null;
    }
  }

  /// Delete custom data
  Future<void> deleteData(String key) async {
    try {
      await _secureStorage.delete(key: key);
    } catch (e) {
      debugPrint('SecureStorageService: Error deleting data: $e');
    }
  }

  /// Save object as JSON
  Future<void> saveObject(String key, Map<String, dynamic> object) async {
    try {
      final jsonString = jsonEncode(object);
      await _secureStorage.write(key: key, value: jsonString);
    } catch (e) {
      debugPrint('SecureStorageService: Error saving object: $e');
      throw CacheException(
        message: 'Failed to save object',
        details: e.toString(),
      );
    }
  }

  /// Read object from JSON
  Future<Map<String, dynamic>?> readObject(String key) async {
    try {
      final jsonString = await _secureStorage.read(key: key);
      if (jsonString == null) return null;
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('SecureStorageService: Error reading object: $e');
      return null;
    }
  }
}
