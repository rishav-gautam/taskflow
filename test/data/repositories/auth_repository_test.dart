import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/repositories/auth_repository_impl.dart';

void main() {
  late MockDataSourceImpl dataSource;
  late AuthRepositoryImpl authRepository;
  late String rawJson;

  setUpAll(() {
    rawJson = File('mock-data.json').readAsStringSync();
  });

  setUp(() async {
    dataSource = MockDataSourceImpl(
      rawJsonData: rawJson,
      enableDelay: false,
    );
    await dataSource.initialize();
    authRepository = AuthRepositoryImpl(dataSource);
  });

  group('AuthRepositoryImpl login & refresh', () {
    test('login succeeds with valid credentials and returns User entity', () async {
      // Ava's credential from mock-data.json
      final user = await authRepository.login(
        'ava.admin@nimbusdigital.test',
        'Password123!',
      );

      expect(user.id, equals('user_001'));
      expect(user.name, equals('Ava Thompson'));
      expect(user.email, equals('ava.admin@nimbusdigital.test'));
    });

    test('login fails and throws AuthException on invalid credentials', () async {
      expect(
        () => authRepository.login('invalid@email.com', 'wrong_pass'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.message,
            'message',
            equals('Invalid email or password.'),
          ),
        ),
      );
    });

    test('refreshToken returns access token from mock response', () async {
      final token = await authRepository.refreshToken('some_refresh_token');
      expect(token, equals('mock.access.token.short_lived'));
    });

    test('logout and checkSession simulated defaults', () async {
      await expectLater(authRepository.logout(), completes);
      final hasSession = await authRepository.checkSession();
      expect(hasSession, isFalse);
    });
  });
}
