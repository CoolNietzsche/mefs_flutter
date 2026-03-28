import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import 'exceptions.dart';

class ErrorHandler {
  static AppException handleError(dynamic error, {StackTrace? stackTrace}) {
    // Log error for debugging
    debugPrint('ErrorHandler: $error');
    if (stackTrace != null) {
      debugPrint('StackTrace: $stackTrace');
    }

    if (error is AppException) {
      return error;
    }

    if (error is SocketException) {
      return NetworkException(
        message: 'No internet connection. Please check your network.',
        details: error.toString(),
      );
    }

    if (error is TimeoutException) {
      return const TimeoutException();
    }

    if (error is FormatException) {
      return ServerException(
        message: ErrorMessages.invalidResponse,
        details: error.toString(),
      );
    }

    if (error is http.ClientException) {
      return NetworkException(
        message: 'Connection failed. Please try again.',
        details: error.toString(),
      );
    }

    if (error is HandshakeException) {
      return NetworkException(
        message: 'SSL/TLS handshake failed. Check server certificate.',
        details: error.toString(),
      );
    }

    // Handle Odoo specific errors
    if (error is Map<String, dynamic>) {
      return _handleOdooError(error);
    }

    return UnknownException(details: error.toString());
  }

  static AppException _handleOdooError(Map<String, dynamic> error) {
    final errorType = error['type'];
    final errorMessage = error['message']?.toString() ?? ErrorMessages.unknownError;
    final errorData = error['data'];

    // Handle session expired
    if (errorMessage.toLowerCase().contains('session') ||
        errorMessage.toLowerCase().contains('unauthorized') ||
        errorType == 'session_invalid') {
      return SessionExpiredException(details: error);
    }

    // Handle authentication errors
    if (errorMessage.toLowerCase().contains('authentication') ||
        errorMessage.toLowerCase().contains('login') ||
        errorMessage.toLowerCase().contains('password') ||
        errorMessage.toLowerCase().contains('credential') ||
        errorType == 'authentication_error') {
      return AuthenticationException(message: errorMessage, details: error);
    }

    // Handle access denied
    if (errorMessage.toLowerCase().contains('access denied') ||
        errorMessage.toLowerCase().contains('permission') ||
        errorType == 'access_denied') {
      return AuthenticationException(
        message: 'Access denied. You do not have permission to perform this action.',
        details: error,
      );
    }

    // Handle record not found
    if (errorMessage.toLowerCase().contains('not found') ||
        errorMessage.toLowerCase().contains('does not exist') ||
        errorType == 'not_found') {
      return NotFoundException(message: errorMessage, details: error);
    }

    // Handle validation errors
    if (errorMessage.toLowerCase().contains('validation') ||
        errorType == 'validation_error') {
      return ValidationException(message: errorMessage, details: error);
    }

    // Default server error
    return ServerException(
      message: errorMessage,
      code: errorType,
      details: errorData,
    );
  }

  static String getErrorMessage(AppException exception) {
    return exception.message;
  }

  static void showErrorSnackBar(BuildContext context, AppException exception) {
    final message = getErrorMessage(exception);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: AppConstants.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        margin: const EdgeInsets.all(AppConstants.spacingM),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'DISMISS',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: AppConstants.successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        margin: const EdgeInsets.all(AppConstants.spacingM),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static void showInfoSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.info_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: AppConstants.infoColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        margin: const EdgeInsets.all(AppConstants.spacingM),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
