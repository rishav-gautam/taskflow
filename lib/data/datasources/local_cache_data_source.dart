import 'package:hive/hive.dart';

/// Holds cached data along with the timestamp when it was cached.
class CacheEntry<T> {
  final T data;
  final DateTime cachedAt;

  const CacheEntry({required this.data, required this.cachedAt});
}

/// Abstraction for local caching of projects and tasks.
abstract interface class LocalCacheDataSource {
  Future<void> initialize();
  Future<void> clear();

  Future<void> cacheProjects(String orgId, List<Map<String, dynamic>> data);
  CacheEntry<List<Map<String, dynamic>>>? getCachedProjects(String orgId);

  Future<void> cacheTasks(String projectId, List<Map<String, dynamic>> data);
  CacheEntry<List<Map<String, dynamic>>>? getCachedTasks(String projectId);
}

class LocalCacheDataSourceImpl implements LocalCacheDataSource {
  static const String _projectsBoxName = 'projects_cache';
  static const String _tasksBoxName = 'tasks_cache';

  Box? _projectsBox;
  Box? _tasksBox;

  @override
  Future<void> initialize() async {
    _projectsBox = await Hive.openBox(_projectsBoxName);
    _tasksBox = await Hive.openBox(_tasksBoxName);
  }

  @override
  Future<void> clear() async {
    await _projectsBox?.clear();
    await _tasksBox?.clear();
  }

  @override
  Future<void> cacheProjects(String orgId, List<Map<String, dynamic>> data) async {
    await _projectsBox?.put(orgId, {
      'timestamp': DateTime.now().toIso8601String(),
      'data': data,
    });
  }

  @override
  CacheEntry<List<Map<String, dynamic>>>? getCachedProjects(String orgId) {
    final raw = _projectsBox?.get(orgId);
    if (raw == null) return null;
    return _parseCacheEntry(raw);
  }

  @override
  Future<void> cacheTasks(String projectId, List<Map<String, dynamic>> data) async {
    await _tasksBox?.put(projectId, {
      'timestamp': DateTime.now().toIso8601String(),
      'data': data,
    });
  }

  @override
  CacheEntry<List<Map<String, dynamic>>>? getCachedTasks(String projectId) {
    final raw = _tasksBox?.get(projectId);
    if (raw == null) return null;
    return _parseCacheEntry(raw);
  }

  CacheEntry<List<Map<String, dynamic>>>? _parseCacheEntry(dynamic raw) {
    try {
      final map = Map<String, dynamic>.from(raw as Map);
      final timestamp = DateTime.parse(map['timestamp'] as String);
      final rawList = (map['data'] as List).cast<dynamic>();
      final data = rawList
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      return CacheEntry(data: data, cachedAt: timestamp);
    } catch (_) {
      return null;
    }
  }
}
