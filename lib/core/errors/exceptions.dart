import '../constants/app_constants.dart';

abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  const AppException(this.message, {this.code, this.details});

  @override
  String toString() => 'AppException: $message (code: $code)';
}

class NetworkException extends AppException {
  const NetworkException({
    String message = ErrorMessages.networkError,
    String? code,
    dynamic details,
  }) : super(message, code: code ?? 'NETWORK_ERROR', details: details);
}

class ServerException extends AppException {
  const ServerException({
    String message = ErrorMessages.serverError,
    String? code,
    dynamic details,
  }) : super(message, code: code ?? 'SERVER_ERROR', details: details);
}

class AuthenticationException extends AppException {
  const AuthenticationException({
    String message = ErrorMessages.authenticationError,
    String? code,
    dynamic details,
  }) : super(message, code: code ?? 'AUTH_ERROR', details: details);
}

class SessionExpiredException extends AppException {
  const SessionExpiredException({
    String message = ErrorMessages.sessionExpired,
    String? code,
    dynamic details,
  }) : super(message, code: code ?? 'SESSION_EXPIRED', details: details);
}

class TimeoutException extends AppException {
  const TimeoutException({
    String message = ErrorMessages.timeoutError,
    String? code,
    dynamic details,
  }) : super(message, code: code ?? 'TIMEOUT_ERROR', details: details);
}

class ValidationException extends AppException {
  const ValidationException({
    String message = 'Validation failed',
    String? code,
    dynamic details,
  }) : super(message, code: code ?? 'VALIDATION_ERROR', details: details);
}

class NotFoundException extends AppException {
  const NotFoundException({
    String message = 'Resource not found',
    String? code,
    dynamic details,
  }) : super(message, code: code ?? 'NOT_FOUND', details: details);
}

class CacheException extends AppException {
  const CacheException({
    String message = 'Cache operation failed',
    String? code,
    dynamic details,
  }) : super(message, code: code ?? 'CACHE_ERROR', details: details);
}

class UnknownException extends AppException {
  const UnknownException({
    String message = ErrorMessages.unknownError,
    String? code,
    dynamic details,
  }) : super(message, code: code ?? 'UNKNOWN_ERROR', details: details);
}
