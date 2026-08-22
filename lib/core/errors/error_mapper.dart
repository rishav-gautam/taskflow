import 'app_exception.dart';

abstract final class ErrorMapper {
  /// Maps any caught error or exception to a user-friendly display string.
  static String mapToUserMessage(Object error) {
    if (error is AppException) {
      return switch (error) {
        AuthException(:final message) => message.isNotEmpty
            ? message
            : 'Authentication failed. Please check your credentials.',
        AuthorizationException(:final message) => message.isNotEmpty
            ? message
            : 'You do not have permission to perform this action.',
        ValidationException(:final message, :final fieldErrors) =>
          fieldErrors != null && fieldErrors.isNotEmpty
              ? '${message.isNotEmpty ? "$message: " : ""}${fieldErrors.values.first}'
              : (message.isNotEmpty ? message : 'Please check the entered information.'),
        NotFoundException(:final message, :final resourceType) =>
          message.isNotEmpty
              ? message
              : (resourceType != null ? '$resourceType not found.' : 'The requested item was not found.'),
        AppTimeoutException(:final message) => message.isNotEmpty
            ? message
            : 'Connection timed out. Please check your network and try again.',
        OfflineException(:final message) => message.isNotEmpty
            ? message
            : 'You appear to be offline. Showing cached data where available.',
        UnknownAppException(:final message) => message.isNotEmpty
            ? message
            : 'An unexpected error occurred. Please try again later.',
      };
    }

    return error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
  }

  /// Maps an error to a short action/resolution hint if applicable.
  static String? getActionHint(Object error) {
    if (error is AppException) {
      return switch (error) {
        AuthException() => 'Sign in again to continue.',
        AuthorizationException() => 'Contact your organization admin for access.',
        ValidationException() => 'Correct the highlighted fields.',
        NotFoundException() => 'Return to the dashboard or refresh the list.',
        AppTimeoutException() => 'Tap retry to reconnect.',
        OfflineException() => 'Check your connection or work with cached data.',
        UnknownAppException() => 'Try again in a moment.',
      };
    }
    return null;
  }
}
