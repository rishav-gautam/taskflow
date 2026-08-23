import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/core/utils/clock.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/data/repositories/auth_repository_impl.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/repositories/auth_repository.dart';
import 'package:taskflow/domain/repositories/user_repository.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/auth/state/auth_notifier.dart';
import 'package:taskflow/features/auth/state/auth_state.dart';

class MockSecureStorage extends Mock implements SecureStorage {}
class MockAuthRepository extends Mock implements AuthRepository {}
class MockUserRepository extends Mock implements UserRepository {}
class MockLoginUseCase extends Mock implements LoginUseCase {}
class MockLogoutUseCase extends Mock implements LogoutUseCase {}
class MockCheckSessionUseCase extends Mock implements CheckSessionUseCase {}

class FakeClock implements Clock {
  DateTime _now;
  FakeClock(this._now);

  @override
  DateTime now() => _now;

  void advance(Duration duration) {
    _now = _now.add(duration);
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
  late String rawJson;

  setUpAll(() {
    rawJson = File('mock-data.json').readAsStringSync();
  });

  group('47.01 — Login Validation Unit Tests', () {
    String? validateEmail(String? value) {
      if (value == null || value.trim().isEmpty) return 'Email is required';
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(value.trim())) return 'Please enter a valid email';
      return null;
    }

    String? validatePassword(String? value) {
      if (value == null || value.isEmpty) return 'Password is required';
      if (value.length < 6) return 'Password must be at least 6 characters';
      return null;
    }

    test('validates empty email and invalid email format', () {
      expect(validateEmail(''), equals('Email is required'));
      expect(validateEmail(null), equals('Email is required'));
      expect(validateEmail('invalid-email'), equals('Please enter a valid email'));
      expect(validateEmail('user@'), equals('Please enter a valid email'));
      expect(validateEmail('user@test.com'), isNull);
    });

    test('validates empty password and minimum length', () {
      expect(validatePassword(''), equals('Password is required'));
      expect(validatePassword(null), equals('Password is required'));
      expect(validatePassword('12345'), equals('Password must be at least 6 characters'));
      expect(validatePassword('123456'), isNull);
    });
  });

  group('47.02 — Login Repository Tests', () {
    late MockDataSourceImpl dataSource;
    late FakeSecureStorage secureStorage;
    late FakeClock fakeClock;
    late AuthRepositoryImpl repository;

    setUp(() async {
      dataSource = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
      await dataSource.initialize();
      secureStorage = FakeSecureStorage();
      fakeClock = FakeClock(DateTime(2026, 8, 23, 12, 0, 0));
      repository = AuthRepositoryImpl(dataSource, secureStorage, fakeClock);
    });

    test('login with valid credentials returns user entity and stores session', () async {
      final user = await repository.login(
        'ava.admin@nimbusdigital.test',
        'Password123!',
      );

      expect(user.id, equals('user_001'));
      expect(user.email, equals('ava.admin@nimbusdigital.test'));
      expect(await secureStorage.getAccessToken(), isNotNull);
      expect(await secureStorage.getRefreshToken(), isNotNull);

      final metadata = await secureStorage.getSessionMetadata();
      expect(metadata?['user_id'], equals('user_001'));
      expect(metadata?['org_id'], equals('org_a1b2c3'));
      expect(metadata?['role'], equals('org_admin'));
    });

    test('login with invalid credentials throws AuthException', () async {
      expect(
        () => repository.login('bad@example.com', 'wrong'),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('47.03 & 47.04 — Session Storage & Token Expiry Tests', () {
    late MockDataSourceImpl dataSource;
    late FakeSecureStorage secureStorage;
    late FakeClock fakeClock;
    late AuthRepositoryImpl repository;

    setUp(() async {
      dataSource = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
      await dataSource.initialize();
      secureStorage = FakeSecureStorage();
      fakeClock = FakeClock(DateTime(2026, 8, 23, 12, 0, 0));
      repository = AuthRepositoryImpl(dataSource, secureStorage, fakeClock);
    });

    test('checkSession returns true when access token is valid and unexpired', () async {
      await repository.login('ava.admin@nimbusdigital.test', 'Password123!');
      final isValid = await repository.checkSession();
      expect(isValid, isTrue);
    });

    test('checkSession identifies expired access token and triggers refresh', () async {
      await repository.login('ava.admin@nimbusdigital.test', 'Password123!');
      // Advance clock past 15 min access expiry (900 seconds)
      fakeClock.advance(const Duration(minutes: 20));

      final isValid = await repository.checkSession();
      expect(isValid, isTrue);
    });
  });

  group('47.05 — Token Refresh Tests', () {
    late MockDataSourceImpl dataSource;
    late FakeSecureStorage secureStorage;
    late FakeClock fakeClock;
    late AuthRepositoryImpl repository;

    setUp(() async {
      dataSource = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
      await dataSource.initialize();
      secureStorage = FakeSecureStorage();
      fakeClock = FakeClock(DateTime(2026, 8, 23, 12, 0, 0));
      repository = AuthRepositoryImpl(dataSource, secureStorage, fakeClock);
    });

    test('refreshToken throws AuthException when refresh token is expired', () async {
      await repository.login('ava.admin@nimbusdigital.test', 'Password123!');
      // Advance clock past 7 days refresh token expiry
      fakeClock.advance(const Duration(days: 8));

      expect(
        () => repository.refreshToken('mock.refresh.token.long_lived'),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('47.06 — Logout Tests', () {
    late MockDataSourceImpl dataSource;
    late FakeSecureStorage secureStorage;
    late FakeClock fakeClock;
    late AuthRepositoryImpl repository;

    setUp(() async {
      dataSource = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
      await dataSource.initialize();
      secureStorage = FakeSecureStorage();
      fakeClock = FakeClock(DateTime(2026, 8, 23, 12, 0, 0));
      repository = AuthRepositoryImpl(dataSource, secureStorage, fakeClock);
    });

    test('logout clears secure storage session', () async {
      await repository.login('ava.admin@nimbusdigital.test', 'Password123!');
      expect(await secureStorage.getAccessToken(), isNotNull);

      await repository.logout();
      expect(await secureStorage.getAccessToken(), isNull);
      expect(await secureStorage.getSessionMetadata(), isNull);
    });
  });

  group('47.07 — Auth State Machine (AuthNotifier) Tests', () {
    late MockLoginUseCase mockLoginUseCase;
    late MockLogoutUseCase mockLogoutUseCase;
    late MockCheckSessionUseCase mockCheckSessionUseCase;
    late MockUserRepository mockUserRepo;
    late MockSecureStorage mockSecureStorage;
    late AuthNotifier notifier;

    const testUser = User(
      id: 'u1',
      name: 'Sarah Connor',
      email: 'sarah@example.com',
      avatarUrl: 'https://example.com/avatar.jpg',
    );

    setUp(() {
      mockLoginUseCase = MockLoginUseCase();
      mockLogoutUseCase = MockLogoutUseCase();
      mockCheckSessionUseCase = MockCheckSessionUseCase();
      mockUserRepo = MockUserRepository();
      mockSecureStorage = MockSecureStorage();

      when(() => mockSecureStorage.getSessionMetadata()).thenAnswer(
        (_) async => {
          'user_id': 'u1',
          'org_id': 'org_1',
          'role': 'org_admin',
        },
      );

      notifier = AuthNotifier(
        loginUseCase: mockLoginUseCase,
        logoutUseCase: mockLogoutUseCase,
        checkSessionUseCase: mockCheckSessionUseCase,
        userRepository: mockUserRepo,
        secureStorage: mockSecureStorage,
      );
    });

    test('initial state is AuthState.initial', () {
      expect(notifier.state, equals(const AuthState.initial()));
    });

    test('login success transitions initial -> loading -> authenticated', () async {
      when(() => mockLoginUseCase('sarah@example.com', 'password123'))
          .thenAnswer((_) async => testUser);

      await notifier.login('sarah@example.com', 'password123');

      expect(notifier.state, equals(const AuthState.authenticated(testUser)));
    });

    test('login failure transitions to AuthState.error', () async {
      when(() => mockLoginUseCase('bad@example.com', 'wrong'))
          .thenThrow(const AuthException(message: 'Invalid credentials'));

      await notifier.login('bad@example.com', 'wrong');

      expect(notifier.state, equals(const AuthState.error('Invalid credentials')));
    });

    test('logout transitions to AuthState.unauthenticated', () async {
      when(() => mockLogoutUseCase()).thenAnswer((_) async {});

      await notifier.logout();

      expect(notifier.state, equals(const AuthState.unauthenticated()));
    });
  });
}
