import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/auth/authorization_service.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';

class MockSecureStorage extends Mock implements SecureStorage {}

void main() {
  late MockSecureStorage mockSecureStorage;
  late AuthorizationService authService;

  setUp(() {
    mockSecureStorage = MockSecureStorage();
    authService = AuthorizationService(mockSecureStorage);
  });

  group('AuthorizationService Business Rules Tests', () {
    test('getCurrentUserContext returns parsed metadata on authenticated session', () async {
      when(() => mockSecureStorage.getSessionMetadata()).thenAnswer(
        (_) async => {
          'user_id': 'user_001',
          'org_id': 'org_a1b2c3',
          'role': 'org_admin',
        },
      );

      final context = await authService.getCurrentUserContext();

      expect(context['userId'], equals('user_001'));
      expect(context['orgId'], equals('org_a1b2c3'));
      expect(context['role'], equals('org_admin'));
    });

    test('getCurrentUserContext throws AuthException if session metadata is absent', () async {
      when(() => mockSecureStorage.getSessionMetadata()).thenAnswer((_) async => null);

      expect(
        () => authService.getCurrentUserContext(),
        throwsA(isA<AuthException>()),
      );
    });

    test('checkAdmin succeeds for org_admin and throws for member role', () async {
      // 1. Admin case
      when(() => mockSecureStorage.getSessionMetadata()).thenAnswer(
        (_) async => {
          'user_id': 'user_001',
          'org_id': 'org_a1b2c3',
          'role': 'org_admin',
        },
      );
      await expectLater(authService.checkAdmin(), completes);

      // 2. Member case
      when(() => mockSecureStorage.getSessionMetadata()).thenAnswer(
        (_) async => {
          'user_id': 'user_002',
          'org_id': 'org_a1b2c3',
          'role': 'member',
        },
      );
      expect(
        () => authService.checkAdmin(),
        throwsA(isA<AuthorizationException>()),
      );
    });

    test('checkProjectDelete succeeds for matching org admin and throws for mismatched org or role', () async {
      // 1. Valid project delete case
      when(() => mockSecureStorage.getSessionMetadata()).thenAnswer(
        (_) async => {
          'user_id': 'user_001',
          'org_id': 'org_a1b2c3',
          'role': 'org_admin',
        },
      );
      await expectLater(authService.checkProjectDelete('org_a1b2c3'), completes);

      // 2. Mismatched org case
      expect(
        () => authService.checkProjectDelete('org_different'),
        throwsA(isA<AuthorizationException>()),
      );

      // 3. Member role case
      when(() => mockSecureStorage.getSessionMetadata()).thenAnswer(
        (_) async => {
          'user_id': 'user_002',
          'org_id': 'org_a1b2c3',
          'role': 'member',
        },
      );
      expect(
        () => authService.checkProjectDelete('org_a1b2c3'),
        throwsA(isA<AuthorizationException>()),
      );
    });

    test('checkMemberManagement succeeds for matching org admin and throws for mismatched org or role', () async {
      // 1. Valid member management case
      when(() => mockSecureStorage.getSessionMetadata()).thenAnswer(
        (_) async => {
          'user_id': 'user_001',
          'org_id': 'org_a1b2c3',
          'role': 'org_admin',
        },
      );
      await expectLater(authService.checkMemberManagement('org_a1b2c3'), completes);

      // 2. Mismatched org case
      expect(
        () => authService.checkMemberManagement('org_different'),
        throwsA(isA<AuthorizationException>()),
      );

      // 3. Member role case
      when(() => mockSecureStorage.getSessionMetadata()).thenAnswer(
        (_) async => {
          'user_id': 'user_002',
          'org_id': 'org_a1b2c3',
          'role': 'member',
        },
      );
      expect(
        () => authService.checkMemberManagement('org_a1b2c3'),
        throwsA(isA<AuthorizationException>()),
      );
    });

    test('checkCrossOrgAssignment succeeds for same org and throws for mismatched orgs', () {
      // 1. Same org
      expect(
        () => authService.checkCrossOrgAssignment(
          assigneeOrgId: 'org_a1b2c3',
          projectOrgId: 'org_a1b2c3',
        ),
        returnsNormally,
      );

      // 2. Different orgs
      expect(
        () => authService.checkCrossOrgAssignment(
          assigneeOrgId: 'org_d4e5f6',
          projectOrgId: 'org_a1b2c3',
        ),
        throwsA(isA<AuthorizationException>()),
      );
    });
  });
}
