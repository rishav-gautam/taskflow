import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/data/models/models.dart';
import 'package:taskflow/data/repositories/auth_repository_impl.dart';
import 'package:taskflow/data/repositories/project_repository_impl.dart';
import 'package:taskflow/data/repositories/task_repository_impl.dart';
import 'package:taskflow/domain/entities/entities.dart';

import '../../helpers/test_isolation_helpers.dart';

void main() {
  group('54.01 — Reset Mock Data & Isolation', () {
    test('fresh MockDataSource instances are completely isolated', () async {
      final ds1 = await createTestMockDataSource();
      final ds2 = await createTestMockDataSource();

      final initialTasks1 = await ds1.getTasks();
      final initialTasks2 = await ds2.getTasks();
      expect(initialTasks1.length, equals(initialTasks2.length));

      // Modify ds1
      await ds1.createTask(
        TaskModel(
          id: 'isolated_task_1',
          projectId: 'proj_1001',
          title: 'Only in ds1',
          description: 'Desc',
          status: TaskStatus.todo,
          priority: TaskPriority.medium,
          dueDate: DateTime(2026, 12, 31),
          createdAt: DateTime(2026, 1, 1),
        ),
      );

      final updatedTasks1 = await ds1.getTasks();
      final updatedTasks2 = await ds2.getTasks();

      expect(updatedTasks1.length, equals(initialTasks1.length + 1));
      expect(updatedTasks2.length, equals(initialTasks2.length));
    });
  });

  group('54.02 — Reset Cache & Isolation', () {
    test('TestLocalCacheDataSource clears all cached items on reset', () async {
      final cache = TestLocalCacheDataSource();

      await cache.cacheProjects('org_test', [
        {'id': 'p1', 'name': 'Cached Project'},
      ]);
      await cache.cacheTasks('p1', [
        {'id': 't1', 'title': 'Cached Task'},
      ]);

      expect(cache.getCachedProjects('org_test'), isNotNull);
      expect(cache.getCachedTasks('p1'), isNotNull);

      cache.reset();

      expect(cache.getCachedProjects('org_test'), isNull);
      expect(cache.getCachedTasks('p1'), isNull);
    });
  });

  group('54.03 — Repository Overrides & Container Isolation', () {
    test('ProviderContainer overrides remain isolated between instances', () async {
      final ds = await createTestMockDataSource();
      final storage1 = TestSecureStorage();
      final storage2 = TestSecureStorage();
      final clock = TestClock();
      final cache = TestLocalCacheDataSource();

      final authRepo1 = AuthRepositoryImpl(ds, storage1, clock);
      final authRepo2 = AuthRepositoryImpl(ds, storage2, clock);

      final projectRepo1 = ProjectRepositoryImpl(ds, authRepo1, cache);
      final projectRepo2 = ProjectRepositoryImpl(ds, authRepo2, cache);

      final container1 = ProviderContainer(
        overrides: [
          projectRepositoryProvider.overrideWithValue(projectRepo1),
          authRepositoryProvider.overrideWithValue(authRepo1),
        ],
      );
      final container2 = ProviderContainer(
        overrides: [
          projectRepositoryProvider.overrideWithValue(projectRepo2),
          authRepositoryProvider.overrideWithValue(authRepo2),
        ],
      );
      addTearDown(container1.dispose);
      addTearDown(container2.dispose);

      expect(
        container1.read(projectRepositoryProvider),
        isNot(same(container2.read(projectRepositoryProvider))),
      );
    });
  });

  group('54.04 — Clock Overrides & Time Travel', () {
    test('TestClock advances accurately without system clock dependency', () {
      final initialTime = DateTime(2026, 1, 1, 10, 0, 0);
      final clock = TestClock(initialTime);

      expect(clock.now(), equals(initialTime));

      clock.advance(const Duration(minutes: 30));
      expect(clock.now(), equals(DateTime(2026, 1, 1, 10, 30, 0)));

      clock.setTime(DateTime(2027, 5, 20, 15, 0, 0));
      expect(clock.now(), equals(DateTime(2027, 5, 20, 15, 0, 0)));
    });
  });

  group('54.05 — Execution-Order Independence', () {
    test('Step A does not affect Step B in subsequent independent operations', () async {
      final ds = await createTestMockDataSource();
      final storage = TestSecureStorage();
      final clock = TestClock();
      final cache = TestLocalCacheDataSource();

      final authRepo = AuthRepositoryImpl(ds, storage, clock);
      await authRepo.login('ava.admin@nimbusdigital.test', 'Password123!');

      final taskRepo = TaskRepositoryImpl(ds, authRepo, cache);

      // Create a task in Step A
      final created = await taskRepo.createTask(
        Task(
          id: 'independent_task_test',
          projectId: 'proj_1001',
          title: 'Independent Task',
          description: 'Testing independence',
          status: TaskStatus.todo,
          priority: TaskPriority.low,
          dueDate: DateTime(2026, 12, 31),
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      expect(created.id, equals('independent_task_test'));

      // Delete the task so state is clean
      await taskRepo.deleteTask('independent_task_test');
    });

    test('Step B observes clean initial baseline state', () async {
      final ds = await createTestMockDataSource();
      final storage = TestSecureStorage();
      final clock = TestClock();
      final cache = TestLocalCacheDataSource();

      final authRepo = AuthRepositoryImpl(ds, storage, clock);
      await authRepo.login('ava.admin@nimbusdigital.test', 'Password123!');

      final taskRepo = TaskRepositoryImpl(ds, authRepo, cache);
      final tasks = await taskRepo.getTasksByProject('proj_1001');

      expect(tasks.any((t) => t.id == 'independent_task_test'), isFalse);
    });
  });
}
