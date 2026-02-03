/// Base exception class لكل الأخطاء
abstract class AppException implements Exception {
  final String message;
  AppException(this.message);

  @override
  String toString() => message;
}

/// Firebase related exceptions
class AppFirebaseException extends AppException {
  AppFirebaseException(String message) : super('Firebase: $message');
}

/// Validation exceptions
class ValidationException extends AppException {
  final String field;
  ValidationException(this.field, String message)
      : super('Validation Error ($field): $message');
}

/// Authentication exceptions
class AuthException extends AppException {
  AuthException(String message) : super('Auth: $message');
}

/// Network exceptions
class NetworkException extends AppException {
  NetworkException(String message) : super('Network: $message');
}

/// Not found exceptions
class NotFoundException extends AppException {
  NotFoundException(String message) : super('Not Found: $message');
}

/// Permission exceptions
class PermissionException extends AppException {
  PermissionException(String message) : super('Permission: $message');
}

/// Server exceptions
class ServerException extends AppException {
  ServerException(String message) : super('Server: $message');
}
