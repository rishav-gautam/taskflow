import '../../core/errors/app_exception.dart';
import '../../core/utils/clock.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/mock_data_source.dart';
import '../datasources/secure_storage.dart';
import '../models/models.dart';

class AuthRepositoryImpl implements AuthRepository {
  final MockDataSource _dataSource;
  final SecureStorage _secureStorage;
  final Clock _clock;

  AuthRepositoryImpl(this._dataSource, this._secureStorage, this._clock);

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

    // Fetch the mock response to retrieve access and refresh tokens
    final response = await _dataSource.getAuthMockResponse();

    // Store tokens with calculated expiries (900s access, 604800s refresh)
    final now = _clock.now();
    final accessExpiry = now.add(Duration(seconds: response.accessTokenExpiresInSeconds));
    final refreshExpiry = now.add(Duration(seconds: response.refreshTokenExpiresInSeconds));

    await _secureStorage.saveAccessToken(response.accessToken, accessExpiry);
    await _secureStorage.saveRefreshToken(response.refreshToken, refreshExpiry);

    // Save session metadata
    await _secureStorage.saveSessionMetadata(
      userId: userModel.id,
      orgId: match['org_id'] as String? ?? '',
      role: match['role'] as String? ?? 'member',
    );

    return userModel.toDomain();
  }

  @override
  Future<void> logout() async {
    await _secureStorage.clearSession();
  }

  @override
  Future<bool> checkSession() async {
    final metadata = await _secureStorage.getSessionMetadata();
    if (metadata == null) return false;

    // Check refresh token validity
    final refreshExpiry = await _secureStorage.getRefreshTokenExpiresAt();
    if (refreshExpiry == null || refreshExpiry.isBefore(_clock.now())) {
      await logout();
      return false;
    }

    // Ensure access token is valid (automatically refresh if needed)
    try {
      await ensureValidToken();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String> refreshToken(String refreshToken) async {
    final refreshExpiry = await _secureStorage.getRefreshTokenExpiresAt();
    if (refreshExpiry == null || refreshExpiry.isBefore(_clock.now())) {
      throw const AuthException(message: 'Session expired. Please log in again.');
    }

    final response = await _dataSource.getAuthMockResponse();

    final now = _clock.now();
    final accessExpiry = now.add(Duration(seconds: response.accessTokenExpiresInSeconds));
    await _secureStorage.saveAccessToken(response.accessToken, accessExpiry);

    return response.accessToken;
  }

  @override
  Future<void> ensureValidToken() async {
    final accessToken = await _secureStorage.getAccessToken();
    if (accessToken == null) {
      throw const AuthException(message: 'Session expired. Please log in again.');
    }

    final accessExpiry = await _secureStorage.getAccessTokenExpiresAt();
    if (accessExpiry == null || accessExpiry.isBefore(_clock.now())) {
      final refreshExpiry = await _secureStorage.getRefreshTokenExpiresAt();
      if (refreshExpiry == null || refreshExpiry.isBefore(_clock.now())) {
        throw const AuthException(message: 'Session expired. Please log in again.');
      }

      final refreshVal = await _secureStorage.getRefreshToken();
      if (refreshVal == null) {
        throw const AuthException(message: 'Session expired. Please log in again.');
      }

      await refreshToken(refreshVal);
    }
  }
}
