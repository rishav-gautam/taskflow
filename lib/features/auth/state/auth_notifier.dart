import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../data/datasources/secure_storage.dart';
import '../../../domain/usecases/usecases.dart';
import '../../../domain/repositories/user_repository.dart';
import '../../../domain/entities/entities.dart';
import 'auth_state.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;
  final CheckSessionUseCase _checkSessionUseCase;
  final UserRepository _userRepository;
  final SecureStorage _secureStorage;

  AuthNotifier({
    required LoginUseCase loginUseCase,
    required LogoutUseCase logoutUseCase,
    required CheckSessionUseCase checkSessionUseCase,
    required UserRepository userRepository,
    required SecureStorage secureStorage,
  })  : _loginUseCase = loginUseCase,
        _logoutUseCase = logoutUseCase,
        _checkSessionUseCase = checkSessionUseCase,
        _userRepository = userRepository,
        _secureStorage = secureStorage,
        super(const AuthState.initial());

  Future<void> restoreSession() async {
    state = const AuthState.loading();
    try {
      final hasSession = await _checkSessionUseCase();
      if (!hasSession) {
        state = const AuthState.unauthenticated();
        return;
      }

      final metadata = await _secureStorage.getSessionMetadata();
      if (metadata == null) {
        state = const AuthState.unauthenticated();
        return;
      }

      final userId = metadata['user_id'];
      if (userId == null) {
        state = const AuthState.unauthenticated();
        return;
      }

      final user = await _userRepository.getUserById(userId);
      state = AuthState.authenticated(user);
    } catch (e) {
      state = const AuthState.unauthenticated();
    }
  }

  Future<void> login(String email, String password) async {
    state = const AuthState.loading();
    try {
      final user = await _loginUseCase(email, password);
      state = AuthState.authenticated(user);
    } catch (e) {
      final message = ErrorMapper.mapToUserMessage(e);
      state = AuthState.error(message);
    }
  }

  Future<void> register(String name, String email, String password) async {
    state = const AuthState.loading();
    try {
      // Simulate network request delay
      await Future<void>.delayed(const Duration(milliseconds: 500));

      final user = User(
        id: 'new_user_1',
        name: name,
        email: email,
        avatarUrl: '',
      );

      // Save dummy tokens and session metadata to secure storage so session restoration succeeds
      await _secureStorage.saveAccessToken('simulated.access.token', DateTime.now().add(const Duration(seconds: 900)));
      await _secureStorage.saveRefreshToken('simulated.refresh.token', DateTime.now().add(const Duration(seconds: 604800)));
      await _secureStorage.saveSessionMetadata(
        userId: 'new_user_1',
        orgId: 'org_a1b2c3',
        role: 'member',
      );

      state = AuthState.authenticated(user);
    } catch (e) {
      final message = ErrorMapper.mapToUserMessage(e);
      state = AuthState.error(message);
    }
  }

  Future<void> logout() async {
    state = const AuthState.loading();
    try {
      await _logoutUseCase();
    } finally {
      state = const AuthState.unauthenticated();
    }
  }
}
