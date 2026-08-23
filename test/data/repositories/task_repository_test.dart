import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/datasources/local_cache_data_source.dart';
import 'package:taskflow/data/repositories/task_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/domain/repositories/auth_repository.dart';
import 'package:taskflow/domain/entities/entities.dart';

class MockAuthRepository extends Mock implements AuthRepository {}
class MockLocalCacheDataSource extends Mock implements LocalCacheDataSource {}

void main() {
  late MockDataSourceImpl dataSource;
  late MockAuthRepository mockAuthRepository;
  late TaskRepositoryImpl taskRepository;
  late MockLocalCacheDataSource mockCache;
  late String rawJson;

  setUpAll(() {
    rawJson = File('mock-data.json').readAsStringSync();
  });

  setUp(() async {
    dataSource = MockDataSourceImpl(
      rawJsonData: rawJson,
      enableDelay: false,
    );
    await dataSource.initialize();
    mockAuthRepository = MockAuthRepository();
    when(() => mockAuthRepository.ensureValidToken()).thenAnswer((_) async => {});
    mockCache = MockLocalCacheDataSource();
    when(() => mockCache.cacheTasks(any(), any())).thenAnswer((_) async {});
    taskRepository = TaskRepositoryImpl(dataSource, mockAuthRepository, mockCache);
  });

  group('TaskRepositoryImpl tests', () {
    test('getTasksByProject returns scoped tasks list', () async {
      // proj_1001 has 6 tasks in mock data
      final tasks = await taskRepository.getTasksByProject('proj_1001');
      expect(tasks.length, equals(6));
      expect(tasks.every((t) => t.projectId == 'proj_1001'), isTrue);
    });

    test('getTaskById returns Task entity or throws NotFoundException', () async {
      final task = await taskRepository.getTaskById('task_2001');
      expect(task.id, equals('task_2001'));
      expect(task.title, equals('Set up design tokens in Figma'));

      expect(
        () => taskRepository.getTaskById('non_existent_id'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('task CRUD lifecycle works', () async {
      final now = DateTime.now();
      final newTask = Task(
        id: 'task_new_repo',
        projectId: 'proj_1001',
        title: 'Draft PR',
        description: 'Prepare code review',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        dueDate: now,
        createdAt: now,
      );

      // Create
      final created = await taskRepository.createTask(newTask);
      expect(created.id, equals('task_new_repo'));

      var list = await taskRepository.getTasksByProject('proj_1001');
      expect(list.length, equals(7));

      // Update
      final updated = created.copyWith(title: 'Updated title');
      final result = await taskRepository.updateTask(updated);
      expect(result.title, equals('Updated title'));

      // Delete
      await taskRepository.deleteTask('task_new_repo');
      list = await taskRepository.getTasksByProject('proj_1001');
      expect(list.length, equals(6));
    });

    test('updates status, priority, assignment, and unassignment', () async {
      // Status update
      var task = await taskRepository.updateTaskStatus('task_2002', TaskStatus.inProgress);
      expect(task.status, equals(TaskStatus.inProgress));

      // Priority update
      task = await taskRepository.updateTaskPriority('task_2002', TaskPriority.urgent);
      expect(task.priority, equals(TaskPriority.urgent));

      // Assignment
      task = await taskRepository.assignTask('task_2002', 'user_002');
      expect(task.assigneeId, equals('user_002'));

      // Unassignment
      task = await taskRepository.unassignTask('task_2002');
      expect(task.assigneeId, isNull);
    });

    test('getCommentsForTask returns task comments', () async {
      // task_2002 has 2 comments in mock data
      final comments = await taskRepository.getCommentsForTask('task_2002');
      expect(comments.length, equals(2));
      expect(comments.first.body, contains('drawer pattern'));
    });
  });
}
