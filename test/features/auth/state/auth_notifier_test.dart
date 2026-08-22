import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/repositories/user_repository.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/auth/state/auth_notifier.dart';
import 'package:taskflow/features/auth/state/auth_state.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}
class MockLogoutUseCase extends Mock implements LogoutUseCase {}
class MockCheckSessionUseCase extends Mock implements CheckSessionUseCase {}
class MockUserRepository extends Mock implements UserRepository {}
class MockSecureStorage extends Mock implements SecureStorage {}

void main() {
  late MockLoginUseCase mockLoginUseCase;
  late MockLogoutUseCase mockLogoutUseCase;
  late MockCheckSessionUseCase mockCheckSessionUseCase;
  late MockUserRepository mockUserRepository;
  late MockSecureStorage mockSecureStorage;
  late AuthNotifier authNotifier;

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    mockLogoutUseCase = MockLogoutUseCase();
    mockCheckSessionUseCase = MockCheckSessionUseCase();
    mockUserRepository = MockUserRepository();
    mockSecureStorage = MockSecureStorage();

    authNotifier = AuthNotifier(
      loginUseCase: mockLoginUseCase,
      logoutUseCase: mockLogoutUseCase,
      checkSessionUseCase: mockCheckSessionUseCase,
      userRepository: mockUserRepository,
      secureStorage: mockSecureStorage,
    );
  });

  group('AuthNotifier tests', () {
    test('initial state is AuthState.initial', () {
      expect(authNotifier.state, equals(const AuthState.initial()));
    });

    test('restoreSession transitions to unauthenticated when no session active', () async {
      when(() => mockCheckSessionUseCase()).thenAnswer((_) async => false);

      await authNotifier.restoreSession();

      expect(authNotifier.state, equals(const AuthState.unauthenticated()));
    });

    test('restoreSession transitions to authenticated when active session and metadata exist', () async {
      const user = User(id: 'user_001', name: 'Ava', email: 'ava@test.com', avatarUrl: '');
      when(() => mockCheckSessionUseCase()).thenAnswer((_) async => true);
      when(() => mockSecureStorage.getSessionMetadata()).thenAnswer((_) async => {
        'user_id': 'user_001',
        'org_id': 'org_1',
        'role': 'org_admin',
      });
      when(() => mockUserRepository.getUserById('user_001')).thenAnswer((_) async => user);

      await authNotifier.restoreSession();

      expect(authNotifier.state, equals(const AuthState.authenticated(user)));
    });

    test('restoreSession transitions to unauthenticated if metadata retrieval throws error', () async {
      when(() => mockCheckSessionUseCase()).thenAnswer((_) async => true);
      when(() => mockSecureStorage.getSessionMetadata()).thenThrow(Exception('Storage error'));

      await authNotifier.restoreSession();

      expect(authNotifier.state, equals(const AuthState.unauthenticated()));
    });

    test('login success transitions to authenticated state', () async {
      const user = User(id: 'user_001', name: 'Ava', email: 'ava@test.com', avatarUrl: '');
      when(() => mockLoginUseCase('ava@test.com', 'password')).thenAnswer((_) async => user);

      await authNotifier.login('ava@test.com', 'password');

      expect(authNotifier.state, equals(const AuthState.authenticated(user)));
    });

    test('login failure transitions to error state', () async {
      when(() => mockLoginUseCase('invalid@email.com', 'pass'))
          .thenThrow(const AuthException(message: 'Invalid credentials'));

      await authNotifier.login('invalid@email.com', 'pass');

      expect(
        authNotifier.state,
        equals(const AuthState.error('Invalid credentials')),
      );
    });

    test('logout transitions to unauthenticated state', () async {
      when(() => mockLogoutUseCase()).thenAnswer((_) async => {});

      await authNotifier.logout();

      expect(authNotifier.state, equals(const AuthState.unauthenticated()));
      verify(() => mockLogoutUseCase()).called(1);
    });

    test('register success transitions to authenticated and saves metadata to secure storage', () async {
      when(() => mockSecureStorage.saveAccessToken(any(), any())).thenAnswer((_) async => {});
      when(() => mockSecureStorage.saveRefreshToken(any(), any())).thenAnswer((_) async => {});
      when(() => mockSecureStorage.saveSessionMetadata(
        userId: any(named: 'userId'),
        orgId: any(named: 'orgId'),
        role: any(named: 'role'),
      )).thenAnswer((_) async => {});

      await authNotifier.register('Ava Thompson', 'ava@test.com', 'Password123!');

      expect(authNotifier.state, isA<Authenticated>().having(
        (s) => s.user.name,
        'name',
        equals('Ava Thompson'),
      ));

      verify(() => mockSecureStorage.saveSessionMetadata(
        userId: 'new_user_1',
        orgId: 'org_a1b2c3',
        role: 'member',
      )).called(1);
    });
  });
}
