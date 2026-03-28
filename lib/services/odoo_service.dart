import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';
import '../core/errors/exceptions.dart';
import '../core/errors/error_handler.dart';

/// Service for handling Odoo JSON-RPC communication
class OdooService {
  String _baseUrl = AppConstants.odooBaseUrl;
  String? _sessionId;
  int? _userId;
  bool _isAuthenticated = false;
  int _retryCount = 0;

  // HTTP client
  final http.Client _httpClient = http.Client();

  // Getters
  String get baseUrl => _baseUrl;
  String? get sessionId => _sessionId;
  int? get userId => _userId;
  bool get isAuthenticated => _isAuthenticated;

  /// Set server URL (for fallback mechanism)
  void setServerUrl(String url) {
    _baseUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
    debugPrint('OdooService: Server URL set to $_baseUrl');
  }

  /// Set session ID
  void setSessionId(String? sessionId) {
    _sessionId = sessionId;
    if (sessionId != null) {
      _isAuthenticated = true;
    }
  }

  /// Set user ID
  void setUserId(int? userId) {
    _userId = userId;
  }

  /// Build full URL for endpoint
  String _buildUrl(String endpoint) {
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    return '$_baseUrl$cleanEndpoint';
  }

  /// Build JSON-RPC request body
  Map<String, dynamic> _buildJsonRpcRequest({
    required String method,
    required Map<String, dynamic> params,
    String jsonrpc = '2.0',
  }) {
    return {
      'jsonrpc': jsonrpc,
      'method': method,
      'params': params,
      'id': DateTime.now().millisecondsSinceEpoch,
    };
  }

  /// Get headers for HTTP requests
  Map<String, String> _getHeaders({bool includeSession = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeSession && _sessionId != null) {
      headers['Cookie'] = 'session_id=$_sessionId';
    }

    return headers;
  }

  /// Parse session ID from response headers
  void _parseSessionFromHeaders(Map<String, String> headers) {
    final setCookie = headers['set-cookie'];
    if (setCookie != null) {
      final sessionMatch = RegExp(r'session_id=([^;]+)').firstMatch(setCookie);
      if (sessionMatch != null) {
        _sessionId = sessionMatch.group(1);
        debugPrint('OdooService: Session ID extracted from headers');
      }
    }
  }

  /// Perform HTTP POST request with retry logic
  Future<http.Response> _post(
    String endpoint,
    Map<String, dynamic> body, {
    bool includeSession = true,
    bool useFallback = true,
  }) async {
    try {
      final url = _buildUrl(endpoint);
      final headers = _getHeaders(includeSession: includeSession);
      final encodedBody = jsonEncode(body);

      debugPrint('OdooService: POST $url');
      debugPrint('OdooService: Body: $encodedBody');

      final response = await _httpClient
          .post(
            Uri.parse(url),
            headers: headers,
            body: encodedBody,
          )
          .timeout(AppConstants.apiTimeout);

      // Parse session from response if present
      _parseSessionFromHeaders(response.headers);

      debugPrint('OdooService: Response status: ${response.statusCode}');
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        _retryCount = 0; // Reset retry count on success
        return response;
      } else {
        throw ServerException(
          message: 'HTTP ${response.statusCode}: ${response.reasonPhrase}',
          details: response.body,
        );
      }
    } on SocketException catch (e) {
      // Try fallback URL if primary fails
      if (useFallback && _baseUrl == AppConstants.odooBaseUrl) {
        debugPrint('OdooService: Primary URL failed, trying fallback...');
        setServerUrl(AppConstants.odooFallbackUrl);
        return _post(endpoint, body, includeSession: includeSession, useFallback: false);
      }
      throw NetworkException(details: e.toString());
    } on TimeoutException {
      throw const TimeoutException();
    } catch (e) {
      throw ErrorHandler.handleError(e);
    }
  }

  /// Authenticate user with Odoo
  Future<Map<String, dynamic>> authenticate({
    required String username,
    required String password,
    String db = AppConstants.odooDatabase,
  }) async {
    try {
      final params = {
        'db': db,
        'login': username,
        'password': password,
      };

      final requestBody = _buildJsonRpcRequest(
        method: 'call',
        params: params,
      );

      final response = await _post(
        ApiEndpoints.webSessionPath,
        requestBody,
        includeSession: false,
      );

      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      // Check for JSON-RPC error
      if (responseData.containsKey('error')) {
        final error = responseData['error'] as Map<String, dynamic>;
        throw ErrorHandler.handleError(error);
      }

      final result = responseData['result'] as Map<String, dynamic>?;

      if (result == null) {
        throw const AuthenticationException(
          message: 'Invalid response from server',
        );
      }

      // Check if authentication was successful
      if (result['uid'] == null || result['uid'] == false) {
        throw const AuthenticationException();
      }

      // Extract session ID from cookies if not already set
      if (_sessionId == null) {
        _parseSessionFromHeaders(response.headers);
      }

      // Update authentication state
      _userId = result['uid'] as int?;
      _isAuthenticated = true;

      debugPrint('OdooService: Authentication successful, uid: $_userId');

      return result;
    } on AppException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handleError(e);
    }
  }

  /// Check session validity
  Future<bool> checkSession() async {
    if (_sessionId == null || _userId == null) {
      return false;
    }

    try {
      // Try to read user info to verify session
      final result = await callKw({
        'model': 'res.users',
        'method': 'read',
        'args': [_userId, ['name', 'login']],
        'kwargs': {},
      });

      return result != null && result is List && result.isNotEmpty;
    } catch (e) {
      debugPrint('OdooService: Session check failed: $e');
      _isAuthenticated = false;
      return false;
    }
  }

  /// Logout and destroy session
  Future<void> logout() async {
    try {
      if (_sessionId != null) {
        final requestBody = _buildJsonRpcRequest(
          method: 'call',
          params: {},
        );

        await _post(
          ApiEndpoints.webLogoutPath,
          requestBody,
        ).timeout(const Duration(seconds: 5));
      }
    } catch (e) {
      debugPrint('OdooService: Logout error (ignored): $e');
    } finally {
      _sessionId = null;
      _userId = null;
      _isAuthenticated = false;
    }
  }

  /// Call Odoo model method (call_kw equivalent)
  Future<dynamic> callKw({
    required String model,
    required String method,
    required List<dynamic> args,
    Map<String, dynamic> kwargs = const {},
  }) async {
    try {
      final params = {
        'model': model,
        'method': method,
        'args': args,
        'kwargs': kwargs,
      };

      final requestBody = _buildJsonRpcRequest(
        method: 'call',
        params: params,
      );

      final response = await _post(
        ApiEndpoints.jsonRpcPath,
        requestBody,
      );

      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      // Check for JSON-RPC error
      if (responseData.containsKey('error')) {
        final error = responseData['error'] as Map<String, dynamic>;
        throw ErrorHandler.handleError(error);
      }

      return responseData['result'];
    } on AppException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handleError(e);
    }
  }

  /// Search and read records from Odoo
  Future<List<dynamic>> searchRead({
    required String model,
    required List<dynamic> domain,
    required List<String> fields,
    int offset = 0,
    int? limit,
    String? order,
    Map<String, dynamic> context = const {},
  }) async {
    final kwargs = {
      'fields': fields,
      'offset': offset,
      'context': context,
    };

    if (limit != null) {
      kwargs['limit'] = limit;
    }

    if (order != null) {
      kwargs['order'] = order;
    }

    final result = await callKw(
      model: model,
      method: 'search_read',
      args: [domain],
      kwargs: kwargs,
    );

    if (result == null) {
      return [];
    }

    if (result is! List) {
      throw ServerException(
        message: 'Invalid response format from server',
        details: result,
      );
    }

    return result;
  }

  /// Read specific records
  Future<List<dynamic>> read({
    required String model,
    required List<int> ids,
    required List<String> fields,
    Map<String, dynamic> context = const {},
  }) async {
    final result = await callKw(
      model: model,
      method: 'read',
      args: [ids, fields],
      kwargs: {'context': context},
    );

    if (result == null) {
      return [];
    }

    return result as List<dynamic>;
  }

  /// Search for record IDs
  Future<List<int>> search({
    required String model,
    required List<dynamic> domain,
    int offset = 0,
    int? limit,
    String? order,
    Map<String, dynamic> context = const {},
  }) async {
    final kwargs = {
      'offset': offset,
      'context': context,
    };

    if (limit != null) {
      kwargs['limit'] = limit;
    }

    if (order != null) {
      kwargs['order'] = order;
    }

    final result = await callKw(
      model: model,
      method: 'search',
      args: [domain],
      kwargs: kwargs,
    );

    if (result == null) {
      return [];
    }

    return (result as List<dynamic>).cast<int>();
  }

  /// Get record count
  Future<int> count({
    required String model,
    required List<dynamic> domain,
    Map<String, dynamic> context = const {},
  }) async {
    final result = await callKw(
      model: model,
      method: 'search_count',
      args: [domain],
      kwargs: {'context': context},
    );

    return result as int? ?? 0;
  }

  /// Clear session and reset state
  void clearSession() {
    _sessionId = null;
    _userId = null;
    _isAuthenticated = false;
    _retryCount = 0;
    _baseUrl = AppConstants.odooBaseUrl;
    debugPrint('OdooService: Session cleared');
  }

  /// Dispose resources
  void dispose() {
    _httpClient.close();
    clearSession();
  }
}
