import 'package:equatable/equatable.dart';

/// Base class for all domain and application exceptions in TaskFlow.
sealed class AppException extends Equatable implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  const AppException({
    required this.message,
    this.code,
    this.details,
  });

  @override
  List<Object?> get props => [message, code, details];

  @override
  String toString() => 'AppException(code: $code, message: $message, details: $details)';
}

/// Authentication failures (invalid credentials, expired tokens, session loss).
final class AuthException extends AppException {
  const AuthException({
    required super.message,
    super.code = 'AUTH_ERROR',
    super.details,
  });
}

/// Authorization / Permission failures (e.g. non-admin delete, cross-org operations).
final class AuthorizationException extends AppException {
  const AuthorizationException({
    required super.message,
    super.code = 'FORBIDDEN',
    super.details,
  });
}

/// Validation failures (e.g. blank title, invalid date, malformed input).
final class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  const ValidationException({
    required super.message,
    super.code = 'VALIDATION_ERROR',
    this.fieldErrors,
    super.details,
  });

  @override
  List<Object?> get props => [message, code, details, fieldErrors];
}

/// Resource not found (e.g. project, task, or user does not exist).
final class NotFoundException extends AppException {
  final String? resourceType;
  final String? resourceId;

  const NotFoundException({
    required super.message,
    this.resourceType,
    this.resourceId,
    super.code = 'NOT_FOUND',
    super.details,
  });

  @override
  List<Object?> get props => [message, code, details, resourceType, resourceId];
}

/// Network or operation timeout.
final class AppTimeoutException extends AppException {
  const AppTimeoutException({
    required super.message,
    super.code = 'TIMEOUT',
    super.details,
  });
}

/// Device or network offline state.
final class OfflineException extends AppException {
  const OfflineException({
    required super.message,
    super.code = 'OFFLINE',
    super.details,
  });
}

/// Generic or unexpected failure.
final class UnknownAppException extends AppException {
  const UnknownAppException({
    required super.message,
    super.code = 'UNKNOWN',
    super.details,
  });
}
