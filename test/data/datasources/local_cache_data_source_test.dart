import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:taskflow/data/datasources/local_cache_data_source.dart';

void main() {
  late LocalCacheDataSourceImpl cache;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tempDir.path);
    cache = LocalCacheDataSourceImpl();
    await cache.initialize();
  });

  tearDown(() async {
    await cache.clear();
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('37.08 — LocalCacheDataSourceImpl Tests', () {
    test('cacheProjects + getCachedProjects round-trip works', () async {
      final projectsJson = [
        {'id': 'p_1', 'org_id': 'org_1', 'name': 'Alpha', 'description': 'Desc', 'task_count': 3, 'status': 'active', 'created_at': '2025-01-01T00:00:00.000'},
        {'id': 'p_2', 'org_id': 'org_1', 'name': 'Beta', 'description': 'Desc2', 'task_count': 1, 'status': 'active', 'created_at': '2025-02-01T00:00:00.000'},
      ];

      await cache.cacheProjects('org_1', projectsJson);

      final entry = cache.getCachedProjects('org_1');
      expect(entry, isNotNull);
      expect(entry!.data.length, equals(2));
      expect(entry.data[0]['id'], equals('p_1'));
      expect(entry.data[1]['name'], equals('Beta'));
      expect(entry.cachedAt.isBefore(DateTime.now().add(const Duration(seconds: 1))), isTrue);
    });

    test('cacheTasks + getCachedTasks round-trip works', () async {
      final tasksJson = [
        {'id': 't_1', 'project_id': 'p_1', 'title': 'Task 1', 'description': '', 'status': 'todo', 'priority': 'high', 'assignee_id': 'u_1', 'due_date': '2026-12-31', 'created_at': '2025-01-01T00:00:00.000'},
      ];

      await cache.cacheTasks('p_1', tasksJson);

      final entry = cache.getCachedTasks('p_1');
      expect(entry, isNotNull);
      expect(entry!.data.length, equals(1));
      expect(entry.data[0]['title'], equals('Task 1'));
    });

    test('getCachedProjects returns null when no cache exists', () {
      final entry = cache.getCachedProjects('non_existent_org');
      expect(entry, isNull);
    });

    test('getCachedTasks returns null when no cache exists', () {
      final entry = cache.getCachedTasks('non_existent_project');
      expect(entry, isNull);
    });

    test('clear() removes all cached data', () async {
      await cache.cacheProjects('org_1', [{'id': 'p_1'}]);
      await cache.cacheTasks('p_1', [{'id': 't_1'}]);

      expect(cache.getCachedProjects('org_1'), isNotNull);
      expect(cache.getCachedTasks('p_1'), isNotNull);

      await cache.clear();

      expect(cache.getCachedProjects('org_1'), isNull);
      expect(cache.getCachedTasks('p_1'), isNull);
    });

    test('cache timestamp is stored correctly', () async {
      final before = DateTime.now().subtract(const Duration(seconds: 1));
      await cache.cacheProjects('org_1', [{'id': 'p_1'}]);
      final after = DateTime.now().add(const Duration(seconds: 1));

      final entry = cache.getCachedProjects('org_1');
      expect(entry, isNotNull);
      expect(entry!.cachedAt.isAfter(before), isTrue);
      expect(entry.cachedAt.isBefore(after), isTrue);
    });

    test('caching overwrites previous data for same key', () async {
      await cache.cacheProjects('org_1', [{'id': 'p_1', 'name': 'Old'}]);
      await cache.cacheProjects('org_1', [{'id': 'p_1', 'name': 'New'}, {'id': 'p_2', 'name': 'Extra'}]);

      final entry = cache.getCachedProjects('org_1');
      expect(entry, isNotNull);
      expect(entry!.data.length, equals(2));
      expect(entry.data[0]['name'], equals('New'));
    });
  });
}
