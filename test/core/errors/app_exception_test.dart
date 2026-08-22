import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/core/errors/error_mapper.dart';

void main() {
  group('AppException Hierarchy & Equality', () {
    test('AuthException supports value equality and custom codes', () {
      const ex1 = AuthException(message: 'Invalid credentials', code: 'INVALID_CREDENTIALS');
      const ex2 = AuthException(message: 'Invalid credentials', code: 'INVALID_CREDENTIALS');
      const ex3 = AuthException(message: 'Expired session');

      expect(ex1, equals(ex2));
      expect(ex1, isNot(equals(ex3)));
      expect(ex1.code, equals('INVALID_CREDENTIALS'));
      expect(ex1.toString(), contains('AppException'));
    });

    test('AuthorizationException supports value equality', () {
      const ex1 = AuthorizationException(message: 'Only admins can delete projects');
      const ex2 = AuthorizationException(message: 'Only admins can delete projects');

      expect(ex1, equals(ex2));
      expect(ex1.code, equals('FORBIDDEN'));
    });

    test('ValidationException retains field errors and supports equality', () {
      const ex1 = ValidationException(
        message: 'Invalid input',
        fieldErrors: {'title': 'Title cannot be empty'},
      );
      const ex2 = ValidationException(
        message: 'Invalid input',
        fieldErrors: {'title': 'Title cannot be empty'},
      );
      const ex3 = ValidationException(message: 'Invalid input');

      expect(ex1, equals(ex2));
      expect(ex1, isNot(equals(ex3)));
      expect(ex1.fieldErrors?['title'], equals('Title cannot be empty'));
    });

    test('NotFoundException includes resource type and id', () {
      const ex1 = NotFoundException(
        message: 'Project not found',
        resourceType: 'Project',
        resourceId: 'proj_1001',
      );
      const ex2 = NotFoundException(
        message: 'Project not found',
        resourceType: 'Project',
        resourceId: 'proj_1001',
      );

      expect(ex1, equals(ex2));
      expect(ex1.resourceType, equals('Project'));
      expect(ex1.resourceId, equals('proj_1001'));
    });

    test('AppTimeoutException and OfflineException equality', () {
      const timeout1 = AppTimeoutException(message: 'Request timed out');
      const timeout2 = AppTimeoutException(message: 'Request timed out');
      const offline1 = OfflineException(message: 'No internet connection');
      const offline2 = OfflineException(message: 'No internet connection');

      expect(timeout1, equals(timeout2));
      expect(offline1, equals(offline2));
    });

    test('UnknownAppException fallback', () {
      const ex = UnknownAppException(message: 'Unexpected server response');
      expect(ex.code, equals('UNKNOWN'));
      expect(ex.message, equals('Unexpected server response'));
    });
  });

  group('ErrorMapper Tests', () {
    test('maps AuthException to appropriate message and hint', () {
      const error = AuthException(message: 'Wrong email or password');
      expect(ErrorMapper.mapToUserMessage(error), equals('Wrong email or password'));
      expect(ErrorMapper.getActionHint(error), equals('Sign in again to continue.'));
    });

    test('maps AuthorizationException to message and hint', () {
      const error = AuthorizationException(message: 'Admin access required');
      expect(ErrorMapper.mapToUserMessage(error), equals('Admin access required'));
      expect(ErrorMapper.getActionHint(error), equals('Contact your organization admin for access.'));
    });

    test('maps ValidationException with field error', () {
      const error = ValidationException(
        message: 'Validation failed',
        fieldErrors: {'name': 'Name is required'},
      );
      expect(ErrorMapper.mapToUserMessage(error), contains('Name is required'));
      expect(ErrorMapper.getActionHint(error), equals('Correct the highlighted fields.'));
    });

    test('maps NotFoundException to message and hint', () {
      const error = NotFoundException(message: 'Task task_2001 does not exist');
      expect(ErrorMapper.mapToUserMessage(error), equals('Task task_2001 does not exist'));
      expect(ErrorMapper.getActionHint(error), equals('Return to the dashboard or refresh the list.'));
    });

    test('maps AppTimeoutException and OfflineException to messages and hints', () {
      const timeout = AppTimeoutException(message: 'Operation timed out');
      const offline = OfflineException(message: 'Network offline');

      expect(ErrorMapper.mapToUserMessage(timeout), equals('Operation timed out'));
      expect(ErrorMapper.getActionHint(timeout), equals('Tap retry to reconnect.'));

      expect(ErrorMapper.mapToUserMessage(offline), equals('Network offline'));
      expect(ErrorMapper.getActionHint(offline), equals('Check your connection or work with cached data.'));
    });

    test('handles standard non-AppException objects smoothly', () {
      final genericException = Exception('Generic error occurred');
      expect(ErrorMapper.mapToUserMessage(genericException), equals('Generic error occurred'));
      expect(ErrorMapper.getActionHint(genericException), isNull);
    });
  });
}
