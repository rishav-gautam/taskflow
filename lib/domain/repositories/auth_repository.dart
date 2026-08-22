import '../entities/user.dart';

abstract interface class AuthRepository {
  Future<User> login(String email, String password);
  Future<void> logout();
  Future<bool> checkSession();
  Future<String> refreshToken(String refreshToken);
  Future<void> ensureValidToken();
}
