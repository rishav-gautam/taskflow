import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SecureStorage {
  Future<void> saveAccessToken(String token, DateTime expiresAt);
  Future<String?> getAccessToken();
  Future<DateTime?> getAccessTokenExpiresAt();
  Future<void> saveRefreshToken(String token, DateTime expiresAt);
  Future<String?> getRefreshToken();
  Future<DateTime?> getRefreshTokenExpiresAt();
  Future<void> saveSessionMetadata({
    required String userId,
    required String orgId,
    required String role,
  });
  Future<Map<String, String>?> getSessionMetadata();
  Future<void> clearSession();
  Future<void> saveThemeMode(String mode);
  Future<String?> getThemeMode();
}

class SecureStorageImpl implements SecureStorage {
  final FlutterSecureStorage _storage;

  static const _keyAccessToken = 'access_token';
  static const _keyAccessTokenExpiresAt = 'access_token_expires_at';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyRefreshTokenExpiresAt = 'refresh_token_expires_at';
  static const _keyUserId = 'user_id';
  static const _keyOrgId = 'org_id';
  static const _keyRole = 'role';
  static const _keyThemeMode = 'theme_mode';

  SecureStorageImpl([this._storage = const FlutterSecureStorage()]);

  @override
  Future<void> saveAccessToken(String token, DateTime expiresAt) async {
    await _storage.write(key: _keyAccessToken, value: token);
    await _storage.write(
      key: _keyAccessTokenExpiresAt,
      value: expiresAt.toIso8601String(),
    );
  }

  @override
  Future<String?> getAccessToken() async {
    return _storage.read(key: _keyAccessToken);
  }

  @override
  Future<DateTime?> getAccessTokenExpiresAt() async {
    final raw = await _storage.read(key: _keyAccessTokenExpiresAt);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  @override
  Future<void> saveRefreshToken(String token, DateTime expiresAt) async {
    await _storage.write(key: _keyRefreshToken, value: token);
    await _storage.write(
      key: _keyRefreshTokenExpiresAt,
      value: expiresAt.toIso8601String(),
    );
  }

  @override
  Future<String?> getRefreshToken() async {
    return _storage.read(key: _keyRefreshToken);
  }

  @override
  Future<DateTime?> getRefreshTokenExpiresAt() async {
    final raw = await _storage.read(key: _keyRefreshTokenExpiresAt);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  @override
  Future<void> saveSessionMetadata({
    required String userId,
    required String orgId,
    required String role,
  }) async {
    await _storage.write(key: _keyUserId, value: userId);
    await _storage.write(key: _keyOrgId, value: orgId);
    await _storage.write(key: _keyRole, value: role);
  }

  @override
  Future<Map<String, String>?> getSessionMetadata() async {
    final userId = await _storage.read(key: _keyUserId);
    final orgId = await _storage.read(key: _keyOrgId);
    final role = await _storage.read(key: _keyRole);

    if (userId == null || orgId == null || role == null) {
      return null;
    }

    return {
      'user_id': userId,
      'org_id': orgId,
      'role': role,
    };
  }

  @override
  Future<void> clearSession() async {
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyAccessTokenExpiresAt);
    await _storage.delete(key: _keyRefreshToken);
    await _storage.delete(key: _keyRefreshTokenExpiresAt);
    await _storage.delete(key: _keyUserId);
    await _storage.delete(key: _keyOrgId);
    await _storage.delete(key: _keyRole);
  }

  @override
  Future<void> saveThemeMode(String mode) async {
    await _storage.write(key: _keyThemeMode, value: mode);
  }

  @override
  Future<String?> getThemeMode() async {
    return _storage.read(key: _keyThemeMode);
  }
}
