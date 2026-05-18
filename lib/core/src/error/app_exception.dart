/// Base exception class for application errors
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException(this.message, {this.code, this.originalError});

  @override
  String toString() => message;
}

/// Network related exceptions
class NetworkException extends AppException {
  NetworkException(super.message, {super.code, super.originalError});
}

/// Authentication related exceptions
class AuthException extends AppException {
  AuthException(super.message, {super.code, super.originalError});
}

/// Validation related exceptions
class ValidationException extends AppException {
  ValidationException(super.message, {super.code, super.originalError});
}

/// Server related exceptions
class ServerException extends AppException {
  ServerException(super.message, {super.code, super.originalError});
}

/// Cache related exceptions
class CacheException extends AppException {
  CacheException(super.message, {super.code, super.originalError});
}

/// Not found exceptions
class NotFoundException extends AppException {
  NotFoundException(super.message, {super.code, super.originalError});
}

/// Permission related exceptions
class PermissionException extends AppException {
  PermissionException(super.message, {super.code, super.originalError});
}
