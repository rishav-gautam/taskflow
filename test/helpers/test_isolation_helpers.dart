import 'dart:io';
import 'package:taskflow/core/utils/clock.dart';
import 'package:taskflow/data/datasources/local_cache_data_source.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';

/// Controllable clock implementation for testing time-dependent logic.
class TestClock implements Clock {
  DateTime _current;

  TestClock([DateTime? initial])
      : _current = initial ?? DateTime(2026, 8, 23, 12, 0, 0);

  @override
  DateTime now() => _current;

  void setTime(DateTime time) {
    _current = time;
  }

  void advance(Duration duration) {
    _current = _current.add(duration);
  }
}

/// In-memory secure storage implementation for hermetic test execution.
class TestSecureStorage implements SecureStorage {
  final Map<String, String> _storage = {};

  @override
  Future<void> saveAccessToken(String token, DateTime expiresAt) async {
    _storage['access_token'] = token;
    _storage['access_token_expires_at'] = expiresAt.toIso8601String();
  }

  @override
  Future<String?> getAccessToken() async => _storage['access_token'];

  @override
  Future<DateTime?> getAccessTokenExpiresAt() async {
    final raw = _storage['access_token_expires_at'];
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> saveRefreshToken(String token, DateTime expiresAt) async {
    _storage['refresh_token'] = token;
    _storage['refresh_token_expires_at'] = expiresAt.toIso8601String();
  }

  @override
  Future<String?> getRefreshToken() async => _storage['refresh_token'];

  @override
  Future<DateTime?> getRefreshTokenExpiresAt() async {
    final raw = _storage['refresh_token_expires_at'];
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> saveSessionMetadata({
    required String userId,
    required String orgId,
    required String role,
  }) async {
    _storage['user_id'] = userId;
    _storage['org_id'] = orgId;
    _storage['role'] = role;
  }

  @override
  Future<Map<String, String>?> getSessionMetadata() async {
    final userId = _storage['user_id'];
    final orgId = _storage['org_id'];
    final role = _storage['role'];
    if (userId == null || orgId == null || role == null) return null;
    return {'user_id': userId, 'org_id': orgId, 'role': role};
  }

  @override
  Future<void> clearSession() async {
    _storage.clear();
  }

  @override
  Future<void> saveThemeMode(String mode) async {
    _storage['theme_mode'] = mode;
  }

  @override
  Future<String?> getThemeMode() async => _storage['theme_mode'];

  void reset() {
    _storage.clear();
  }
}

/// In-memory cache data source for hermetic test execution.
class TestLocalCacheDataSource implements LocalCacheDataSource {
  final Map<String, List<Map<String, dynamic>>> _projects = {};
  final Map<String, List<Map<String, dynamic>>> _tasks = {};

  @override
  Future<void> initialize() async {}

  @override
  Future<void> clear() async {
    _projects.clear();
    _tasks.clear();
  }

  @override
  Future<void> cacheProjects(String orgId, List<Map<String, dynamic>> data) async {
    _projects[orgId] = List<Map<String, dynamic>>.from(data);
  }

  @override
  CacheEntry<List<Map<String, dynamic>>>? getCachedProjects(String orgId) {
    final data = _projects[orgId];
    if (data == null) return null;
    return CacheEntry(data: List<Map<String, dynamic>>.from(data), cachedAt: DateTime.now());
  }

  @override
  Future<void> cacheTasks(String projectId, List<Map<String, dynamic>> data) async {
    _tasks[projectId] = List<Map<String, dynamic>>.from(data);
  }

  @override
  CacheEntry<List<Map<String, dynamic>>>? getCachedTasks(String projectId) {
    final data = _tasks[projectId];
    if (data == null) return null;
    return CacheEntry(data: List<Map<String, dynamic>>.from(data), cachedAt: DateTime.now());
  }

  void reset() {
    _projects.clear();
    _tasks.clear();
  }
}

/// Factory helper to produce fresh, pristine instances of [MockDataSourceImpl].
Future<MockDataSourceImpl> createTestMockDataSource({String jsonPath = 'mock-data.json'}) async {
  final rawJson = File(jsonPath).readAsStringSync();
  final ds = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
  await ds.initialize();
  return ds;
}
