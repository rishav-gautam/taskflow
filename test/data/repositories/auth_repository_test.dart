import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/core/utils/clock.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/data/repositories/auth_repository_impl.dart';

class FakeClock implements Clock {
  DateTime time = DateTime(2026, 8, 22, 12, 0, 0);

  @override
  DateTime now() => time;

  void advance(Duration duration) {
    time = time.add(duration);
  }
}

class FakeSecureStorage implements SecureStorage {
  final Map<String, String> _data = {};

  @override
  Future<void> saveAccessToken(String token, DateTime expiresAt) async {
    _data['access_token'] = token;
    _data['access_token_expires_at'] = expiresAt.toIso8601String();
  }

  @override
  Future<String?> getAccessToken() async => _data['access_token'];

  @override
  Future<DateTime?> getAccessTokenExpiresAt() async {
    final raw = _data['access_token_expires_at'];
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> saveRefreshToken(String token, DateTime expiresAt) async {
    _data['refresh_token'] = token;
    _data['refresh_token_expires_at'] = expiresAt.toIso8601String();
  }

  @override
  Future<String?> getRefreshToken() async => _data['refresh_token'];

  @override
  Future<DateTime?> getRefreshTokenExpiresAt() async {
    final raw = _data['refresh_token_expires_at'];
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> saveSessionMetadata({
    required String userId,
    required String orgId,
    required String role,
  }) async {
    _data['user_id'] = userId;
    _data['org_id'] = orgId;
    _data['role'] = role;
  }

  @override
  Future<Map<String, String>?> getSessionMetadata() async {
    final userId = _data['user_id'];
    final orgId = _data['org_id'];
    final role = _data['role'];
    if (userId == null || orgId == null || role == null) return null;
    return {'user_id': userId, 'org_id': orgId, 'role': role};
  }

  @override
  Future<void> clearSession() async {
    _data.clear();
  }

  @override
  Future<void> saveThemeMode(String mode) async {
    _data['theme_mode'] = mode;
  }

  @override
  Future<String?> getThemeMode() async => _data['theme_mode'];
}

void main() {
  late MockDataSourceImpl dataSource;
  late FakeSecureStorage secureStorage;
  late FakeClock clock;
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
    secureStorage = FakeSecureStorage();
    clock = FakeClock();
    authRepository = AuthRepositoryImpl(dataSource, secureStorage, clock);
  });

  group('AuthRepositoryImpl login & refresh', () {
    test('login succeeds with valid credentials, saves tokens and returns User entity', () async {
      final user = await authRepository.login(
        'ava.admin@nimbusdigital.test',
        'Password123!',
      );

      expect(user.id, equals('user_001'));
      expect(user.name, equals('Ava Thompson'));

      // Check values saved to secure storage
      expect(await secureStorage.getAccessToken(), equals('mock.access.token.short_lived'));
      expect(await secureStorage.getRefreshToken(), equals('mock.refresh.token.long_lived'));

      final accessExpiry = await secureStorage.getAccessTokenExpiresAt();
      final refreshExpiry = await secureStorage.getRefreshTokenExpiresAt();
      expect(accessExpiry, equals(clock.now().add(const Duration(seconds: 900))));
      expect(refreshExpiry, equals(clock.now().add(const Duration(seconds: 604800))));

      final metadata = await secureStorage.getSessionMetadata();
      expect(metadata, equals({
        'user_id': 'user_001',
        'org_id': 'org_a1b2c3',
        'role': 'org_admin',
      }));
    });

    test('login fails and throws AuthException on invalid credentials', () async {
      expect(
        () => authRepository.login('invalid@email.com', 'wrong_pass'),
        throwsA(isA<AuthException>()),
      );
    });

    test('checkSession handles valid access token', () async {
      await authRepository.login('ava.admin@nimbusdigital.test', 'Password123!');
      final hasSession = await authRepository.checkSession();
      expect(hasSession, isTrue);
    });

    test('checkSession handles expired access + valid refresh by auto-renewing access token', () async {
      await authRepository.login('ava.admin@nimbusdigital.test', 'Password123!');

      // Advance clock past access token expiry (e.g. 16 minutes), but before refresh expiry (e.g. 7 days)
      clock.advance(const Duration(minutes: 16));

      // checkSession should detect access token is expired, but refresh token is valid.
      // It should auto-refresh the access token and return true.
      final hasSession = await authRepository.checkSession();
      expect(hasSession, isTrue);

      // Access token expiry should be updated to 15 minutes in the future of the advanced time
      final newExpiry = await secureStorage.getAccessTokenExpiresAt();
      expect(newExpiry, equals(clock.now().add(const Duration(seconds: 900))));
    });

    test('checkSession returns false when both access and refresh tokens are expired', () async {
      await authRepository.login('ava.admin@nimbusdigital.test', 'Password123!');

      // Advance clock past both access and refresh token expiry (e.g. 8 days)
      clock.advance(const Duration(days: 8));

      final hasSession = await authRepository.checkSession();
      expect(hasSession, isFalse);

      // Secure storage should have been cleared on session expiration detection
      expect(await secureStorage.getAccessToken(), isNull);
    });

    test('refreshToken updates access token and expiry in secure storage', () async {
      // Mock refresh token is valid initially
      await secureStorage.saveRefreshToken('my_refresh', clock.now().add(const Duration(days: 1)));

      final newAccessToken = await authRepository.refreshToken('my_refresh');
      expect(newAccessToken, equals('mock.access.token.short_lived'));

      final accessExpiry = await secureStorage.getAccessTokenExpiresAt();
      expect(accessExpiry, equals(clock.now().add(const Duration(seconds: 900))));
    });

    test('refreshToken throws AuthException if refresh token is expired', () async {
      // Set expired refresh token
      await secureStorage.saveRefreshToken('expired_refresh', clock.now().subtract(const Duration(seconds: 1)));

      expect(
        () => authRepository.refreshToken('expired_refresh'),
        throwsA(isA<AuthException>()),
      );
    });
  });
}
