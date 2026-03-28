import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'MEFS';
  static const String appFullName = 'Mobile ERP Frontend System';
  static const String appVersion = '1.0.0';
  
  // Odoo Backend Configuration
  static const String odooBaseUrl = 'https://erp.messeret.com';
  static const String odooFallbackUrl = 'http://91.107.204.59:10018';
  static const String odooDatabase = 'mml_db1';
  static const int odooVersion = 16; // Auto-detect or use latest stable
  
  // API Configuration
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectionTimeout = Duration(seconds: 10);
  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 2);
  
  // Storage Keys
  static const String storageKeyUsername = 'mefs_username';
  static const String storageKeyPassword = 'mefs_password';
  static const String storageKeySessionId = 'mefs_session_id';
  static const String storageKeyUserId = 'mefs_user_id';
  static const String storageKeyServerUrl = 'mefs_server_url';
  static const String storageKeyIsLoggedIn = 'mefs_is_logged_in';
  
  // Colors
  static const Color primaryColor = Color(0xFF0A1F44);
  static const Color primaryColorLight = Color(0xFF1A3A6B);
  static const Color primaryColorDark = Color(0xFF051229);
  static const Color accentColor = Color(0xFF00B4D8);
  static const Color secondaryColor = Color(0xFF48CAE4);
  
  static const Color successColor = Color(0xFF28A745);
  static const Color errorColor = Color(0xFFDC3545);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color infoColor = Color(0xFF17A2B8);
  
  static const Color backgroundColor = Color(0xFFF8F9FA);
  static const Color surfaceColor = Colors.white;
  static const Color textPrimaryColor = Color(0xFF212529);
  static const Color textSecondaryColor = Color(0xFF6C757D);
  static const Color borderColor = Color(0xFFDEE2E6);
  
  // Typography
  static const double fontSizeSmall = 12.0;
  static const double fontSizeRegular = 14.0;
  static const double fontSizeMedium = 16.0;
  static const double fontSizeLarge = 18.0;
  static const double fontSizeXLarge = 20.0;
  static const double fontSizeXXLarge = 24.0;
  static const double fontSizeTitle = 28.0;
  
  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;
  
  // Border Radius
  static const double borderRadiusSmall = 4.0;
  static const double borderRadiusMedium = 8.0;
  static const double borderRadiusLarge = 12.0;
  static const double borderRadiusXLarge = 16.0;
  static const double borderRadiusCircular = 100.0;
  
  // Animation Durations
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
}

class ApiEndpoints {
  // JSON-RPC endpoints
  static const String jsonRpcPath = '/jsonrpc';
  static const String webSessionPath = '/web/session/authenticate';
  static const String webLogoutPath = '/web/session/destroy';
  
  // Common Odoo models
  static const String modelResPartner = 'res.partner';
  static const String modelResUsers = 'res.users';
  static const String modelResCompany = 'res.company';
}

class ErrorMessages {
  static const String networkError = 'Network connection failed. Please check your internet connection.';
  static const String serverError = 'Server error occurred. Please try again later.';
  static const String authenticationError = 'Invalid credentials. Please check your email and password.';
  static const String sessionExpired = 'Session expired. Please login again.';
  static const String unknownError = 'An unexpected error occurred. Please try again.';
  static const String timeoutError = 'Request timed out. Please try again.';
  static const String invalidResponse = 'Invalid response from server.';
  static const String noDataFound = 'No data found.';
  static const String requiredField = 'This field is required.';
  static const String invalidEmail = 'Please enter a valid email address.';
  static const String passwordTooShort = 'Password must be at least 6 characters.';
}
