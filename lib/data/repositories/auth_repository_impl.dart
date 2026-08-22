import '../../core/errors/app_exception.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/mock_data_source.dart';
import '../models/models.dart';

class AuthRepositoryImpl implements AuthRepository {
  final MockDataSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Future<User> login(String email, String password) async {
    final credentials = await _dataSource.getTestCredentials();

    final match = credentials.cast<Map<String, dynamic>?>().firstWhere(
          (c) => c != null && c['email'] == email && c['password'] == password,
          orElse: () => null,
        );

    if (match == null) {
      throw const AuthException(message: 'Invalid email or password.');
    }

    final users = await _dataSource.getUsers();
    final userModel = users.cast<UserModel?>().firstWhere(
          (u) => u != null && u.email.toLowerCase() == email.toLowerCase(),
          orElse: () => null,
        );

    if (userModel == null) {
      throw NotFoundException(
        message: 'User matching credentials not found.',
        resourceType: 'User',
        resourceId: email,
      );
    }

    return userModel.toDomain();
  }

  @override
  Future<void> logout() async {
    // Session state clean-up is handled in Phase 14/16 (SecureSessionStorage & AuthState).
    // In Phase 08, this is a simulated no-op.
  }

  @override
  Future<bool> checkSession() async {
    // Session restoration is handled in Phase 14/16.
    return false;
  }

  @override
  Future<String> refreshToken(String refreshToken) async {
    final response = await _dataSource.getAuthMockResponse();
    // In a real application, token exchange would validate the refresh token.
    // Here we return the mock login access token.
    return response.accessToken;
  }
}
