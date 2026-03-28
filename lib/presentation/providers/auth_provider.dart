import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/error_handler.dart';
import '../../core/errors/exceptions.dart';
import '../../data/models/user_model.dart';
import '../../domain/entities/user.dart';
import '../../services/odoo_service.dart';
import '../../services/secure_storage_service.dart';

/// Provider for managing authentication state
class AuthProvider extends ChangeNotifier {
  final SecureStorageService _storageService;
  final OdooService _odooService;

  AuthProvider(this._storageService, this._odooService);

  // State variables
  User? _currentUser;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _errorMessage;
  bool _rememberMe = true;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;
  bool get rememberMe => _rememberMe;

  /// Set remember me option
  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  /// Set loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Set error message
  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Login with username and password
  Future<bool> login({
    required String username,
    required String password,
    String db = AppConstants.odooDatabase,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      // Attempt authentication
      final result = await _odooService.authenticate(
        username: username,
        password: password,
        db: db,
      );

      // Create user model from response
      _currentUser = UserModel.fromOdooResponse(result);
      _isAuthenticated = true;

      // Save credentials if remember me is enabled
      if (_rememberMe) {
        await _storageService.saveCredentials(
          username: username,
          password: password,
          serverUrl: _odooService.baseUrl,
        );
      }

      // Save session info
      await _storageService.saveSession(
        userId: _currentUser!.id,
        sessionId: _odooService.sessionId,
        serverUrl: _odooService.baseUrl,
      );

      debugPrint('AuthProvider: Login successful for user ${_currentUser!.name}');
      _setLoading(false);
      notifyListeners();
      return true;
    } on AuthenticationException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } on NetworkException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } on ServerException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      final exception = ErrorHandler.handleError(e);
      _setError(exception.message);
      _setLoading(false);
      return false;
    }
  }

  /// Check and perform auto-login on app start
  Future<void> checkAutoLogin() async {
    _setLoading(true);

    try {
      // Check if user was previously logged in
      final isLoggedIn = await _storageService.isLoggedIn();
      
      if (!isLoggedIn) {
        _setLoading(false);
        return;
      }

      // Get stored credentials
      final credentials = await _storageService.getCredentials();
      final username = credentials['username'];
      final password = credentials['password'];
      final serverUrl = credentials['serverUrl'];

      if (username == null || password == null) {
        _setLoading(false);
        return;
      }

      // Set server URL if stored
      if (serverUrl != null) {
        _odooService.setServerUrl(serverUrl);
      }

      // Attempt auto-login
      final success = await login(
        username: username,
        password: password,
      );

      if (!success) {
        // Clear stored credentials if auto-login fails
        await _storageService.clearCredentials();
      }
    } catch (e) {
      debugPrint('AuthProvider: Auto-login error: $e');
      await _storageService.clearCredentials();
    } finally {
      _setLoading(false);
    }
  }

  /// Restore session from stored data
  Future<bool> restoreSession() async {
    try {
      final session = await _storageService.getSession();
      final userId = session['userId'] as int?;
      final sessionId = session['sessionId'] as String?;
      final serverUrl = session['serverUrl'] as String?;

      if (userId == null || sessionId == null) {
        return false;
      }

      // Restore session in Odoo service
      _odooService.setUserId(userId);
      _odooService.setSessionId(sessionId);
      
      if (serverUrl != null) {
        _odooService.setServerUrl(serverUrl);
      }

      // Verify session is still valid
      final isValid = await _odooService.checkSession();
      
      if (isValid) {
        _isAuthenticated = true;
        notifyListeners();
        return true;
      } else {
        // Session expired, clear it
        await logout();
        return false;
      }
    } catch (e) {
      debugPrint('AuthProvider: Session restore error: $e');
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    _setLoading(true);

    try {
      // Call Odoo logout
      await _odooService.logout();
    } catch (e) {
      debugPrint('AuthProvider: Logout error: $e');
    } finally {
      // Clear local state regardless of server response
      _currentUser = null;
      _isAuthenticated = false;
      _errorMessage = null;

      // Clear stored data
      await _storageService.clearAll();

      _setLoading(false);
      notifyListeners();
    }
  }

  /// Refresh current user data
  Future<void> refreshUserData() async {
    if (_currentUser == null) return;

    try {
      final result = await _odooService.read(
        model: 'res.users',
        ids: [_currentUser!.id],
        fields: ['name', 'email', 'login', 'company_id', 'lang', 'tz'],
      );

      if (result.isNotEmpty) {
        final userData = result.first as Map<String, dynamic>;
        _currentUser = UserModel.fromJson({
          ...userData,
          'uid': _currentUser!.id,
          'session_id': _odooService.sessionId,
          'server_url': _odooService.baseUrl,
        });
        notifyListeners();
      }
    } catch (e) {
      debugPrint('AuthProvider: Refresh user data error: $e');
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    String? name,
    String? email,
    String? lang,
    String? tz,
  }) async {
    if (_currentUser == null) return false;

    _setLoading(true);

    try {
      final values = <String, dynamic>{};
      if (name != null) values['name'] = name;
      if (email != null) values['email'] = email;
      if (lang != null) values['lang'] = lang;
      if (tz != null) values['tz'] = tz;

      if (values.isEmpty) {
        _setLoading(false);
        return true;
      }

      await _odooService.callKw(
        model: 'res.users',
        method: 'write',
        args: [
          [_currentUser!.id],
          values,
        ],
      );

      // Refresh user data after update
      await refreshUserData();

      _setLoading(false);
      return true;
    } catch (e) {
      final exception = ErrorHandler.handleError(e);
      _setError(exception.message);
      _setLoading(false);
      return false;
    }
  }

  /// Change password
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) return false;

    _setLoading(true);

    try {
      await _odooService.callKw(
        model: 'res.users',
        method: 'change_password',
        args: [oldPassword, newPassword],
      );

      // Update stored password if remember me is enabled
      if (_rememberMe) {
        final credentials = await _storageService.getCredentials();
        final username = credentials['username'];
        if (username != null) {
          await _storageService.saveCredentials(
            username: username,
            password: newPassword,
            serverUrl: _odooService.baseUrl,
          );
        }
      }

      _setLoading(false);
      return true;
    } catch (e) {
      final exception = ErrorHandler.handleError(e);
      _setError(exception.message);
      _setLoading(false);
      return false;
    }
  }

  /// Check if session is valid
  Future<bool> validateSession() async {
    try {
      final isValid = await _odooService.checkSession();
      if (!isValid && _isAuthenticated) {
        // Session expired
        _isAuthenticated = false;
        _errorMessage = ErrorMessages.sessionExpired;
        notifyListeners();
      }
      return isValid;
    } catch (e) {
      return false;
    }
  }

  @override
  void dispose() {
    _odooService.dispose();
    super.dispose();
  }
}
