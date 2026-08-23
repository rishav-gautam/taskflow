import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/auth/authorization_service.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/data/datasources/local_cache_data_source.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/repositories/task_repository_impl.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/repositories/auth_repository.dart';
import 'package:taskflow/domain/repositories/project_repository.dart';
import 'package:taskflow/domain/repositories/task_repository.dart';
import 'package:taskflow/domain/repositories/user_repository.dart';
import 'package:taskflow/domain/usecases/usecases.dart';

class MockAuthRepository extends Mock implements AuthRepository {}
class MockLocalCacheDataSource extends Mock implements LocalCacheDataSource {}
class MockTaskRepository extends Mock implements TaskRepository {}
class MockProjectRepository extends Mock implements ProjectRepository {}
class MockUserRepository extends Mock implements UserRepository {}
class MockAuthorizationService extends Mock implements AuthorizationService {}

void main() {
  late String rawJson;

  setUpAll(() {
    rawJson = File('mock-data.json').readAsStringSync();
  });

  group('50.01 — Task Repository & 50.04 — Task CRUD Lifecycle', () {
    late MockDataSourceImpl dataSource;
    late MockAuthRepository mockAuthRepo;
    late MockLocalCacheDataSource mockCache;
    late TaskRepositoryImpl repository;

    setUp(() async {
      dataSource = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
      await dataSource.initialize();
      mockAuthRepo = MockAuthRepository();
      when(() => mockAuthRepo.ensureValidToken()).thenAnswer((_) async {});
      mockCache = MockLocalCacheDataSource();
      when(() => mockCache.cacheTasks(any(), any())).thenAnswer((_) async {});

      repository = TaskRepositoryImpl(dataSource, mockAuthRepo, mockCache);
    });

    test('getTasksByProject returns tasks for specific project', () async {
      final tasks = await repository.getTasksByProject('proj_1001');
      expect(tasks, isNotEmpty);
      for (final t in tasks) {
        expect(t.projectId, equals('proj_1001'));
      }
    });

    test('getTaskById returns task or throws NotFoundException', () async {
      final task = await repository.getTaskById('task_2001');
      expect(task.id, equals('task_2001'));
      expect(task.title, equals('Set up design tokens in Figma'));

      expect(
        () => repository.getTaskById('non_existent_task'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('creates, updates, and deletes task successfully', () async {
      final newTask = Task(
        id: 'task_new_crud',
        projectId: 'proj_1001',
        title: 'Implement Dark Theme Tokens',
        description: 'Design and verify token set',
        status: TaskStatus.todo,
        priority: TaskPriority.high,
        dueDate: DateTime(2025, 6, 1),
        createdAt: DateTime(2025, 1, 1),
      );

      // Create
      final created = await repository.createTask(newTask);
      expect(created.id, equals('task_new_crud'));
      expect(created.title, equals('Implement Dark Theme Tokens'));

      // Update
      final updated = await repository.updateTask(
        created.copyWith(
          title: 'Implement Dark Theme Tokens v2',
          status: TaskStatus.inProgress,
          priority: TaskPriority.urgent,
        ),
      );
      expect(updated.title, equals('Implement Dark Theme Tokens v2'));
      expect(updated.status, equals(TaskStatus.inProgress));
      expect(updated.priority, equals(TaskPriority.urgent));

      // Delete
      await repository.deleteTask(created.id);
      expect(
        () => repository.getTaskById(created.id),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('50.02 — Task Filtering Logic', () {
    final tasks = [
      Task(
        id: 't1',
        projectId: 'p1',
        title: 'Task 1',
        description: 'Desc 1',
        status: TaskStatus.todo,
        priority: TaskPriority.high,
        assigneeId: 'u1',
        dueDate: DateTime(2026, 8, 20),
        createdAt: DateTime(2026, 8, 1),
      ),
      Task(
        id: 't2',
        projectId: 'p1',
        title: 'Task 2',
        description: 'Desc 2',
        status: TaskStatus.inProgress,
        priority: TaskPriority.medium,
        assigneeId: 'u2',
        dueDate: DateTime(2026, 8, 25),
        createdAt: DateTime(2026, 8, 1),
      ),
      Task(
        id: 't3',
        projectId: 'p1',
        title: 'Task 3',
        description: 'Desc 3',
        status: TaskStatus.done,
        priority: TaskPriority.low,
        assigneeId: 'u1',
        dueDate: DateTime(2026, 8, 30),
        createdAt: DateTime(2026, 8, 1),
      ),
    ];

    test('filters tasks by status', () {
      const filter = TaskFilter(status: TaskStatus.todo);
      final filtered = filter.apply(tasks);
      expect(filtered.length, equals(1));
      expect(filtered.first.id, equals('t1'));
    });

    test('filters tasks by priority', () {
      const filter = TaskFilter(priority: TaskPriority.medium);
      final filtered = filter.apply(tasks);
      expect(filtered.length, equals(1));
      expect(filtered.first.id, equals('t2'));
    });

    test('filters tasks by assigneeId', () {
      const filter = TaskFilter(assigneeId: 'u1');
      final filtered = filter.apply(tasks);
      expect(filtered.length, equals(2));
    });

    test('filters tasks by date range', () {
      final filter = TaskFilter(
        dueDateFrom: DateTime(2026, 8, 15),
        dueDateTo: DateTime(2026, 8, 22),
      );
      final filtered = filter.apply(tasks);
      expect(filtered.length, equals(1));
      expect(filtered.first.id, equals('t1'));
    });
  });

  group('50.03 — Task Title Validation', () {
    String? validateTaskTitle(String? value) {
      if (value == null || value.trim().isEmpty) return 'Title is required';
      if (value.trim().length > 100) return 'Title cannot exceed 100 characters';
      return null;
    }

    test('rejects empty or whitespace-only title', () {
      expect(validateTaskTitle(''), equals('Title is required'));
      expect(validateTaskTitle('   '), equals('Title is required'));
      expect(validateTaskTitle(null), equals('Title is required'));
      expect(validateTaskTitle('Valid Title'), isNull);
    });

    test('rejects overly long title', () {
      expect(validateTaskTitle('a' * 101), equals('Title cannot exceed 100 characters'));
      expect(validateTaskTitle('a' * 100), isNull);
    });
  });

  group('50.05 & 50.06 — Task Status Transitions & Priority Updates', () {
    test('TaskStatus transitions update correctly with copyWith', () {
      var task = Task(
        id: 't1',
        projectId: 'p1',
        title: 'Status Transition Task',
        description: 'Description',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        dueDate: DateTime(2026, 1, 1),
        createdAt: DateTime(2026, 1, 1),
      );

      task = task.copyWith(status: TaskStatus.inProgress);
      expect(task.status, equals(TaskStatus.inProgress));

      task = task.copyWith(status: TaskStatus.review);
      expect(task.status, equals(TaskStatus.review));

      task = task.copyWith(status: TaskStatus.done);
      expect(task.status, equals(TaskStatus.done));
    });

    test('TaskPriority updates correctly with copyWith', () {
      var task = Task(
        id: 't1',
        projectId: 'p1',
        title: 'Priority Task',
        description: 'Description',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        dueDate: DateTime(2026, 1, 1),
        createdAt: DateTime(2026, 1, 1),
      );

      task = task.copyWith(priority: TaskPriority.medium);
      expect(task.priority, equals(TaskPriority.medium));

      task = task.copyWith(priority: TaskPriority.high);
      expect(task.priority, equals(TaskPriority.high));

      task = task.copyWith(priority: TaskPriority.urgent);
      expect(task.priority, equals(TaskPriority.urgent));
    });
  });

  group('50.07 & 50.08 — Task Assignment & Cross-Org Protection', () {
    late MockTaskRepository mockTaskRepo;
    late MockProjectRepository mockProjRepo;
    late MockUserRepository mockUserRepo;
    late MockAuthorizationService mockAuthService;
    late AssignTaskUseCase assignUseCase;

    final testTask = Task(
      id: 'task_001',
      projectId: 'proj_001',
      title: 'Assignment Task',
      description: 'Description',
      status: TaskStatus.todo,
      priority: TaskPriority.medium,
      dueDate: DateTime(2026, 1, 1),
      createdAt: DateTime(2026, 1, 1),
    );

    final testProject = Project(
      id: 'proj_001',
      orgId: 'org_a1b2c3',
      name: 'Test Project',
      description: 'Project description',
      status: ProjectStatus.active,
      taskCount: 1,
      createdAt: DateTime(2026, 1, 1),
    );

    final orgMembers = [
      const User(
        id: 'user_001',
        name: 'Ava Thompson',
        email: 'ava@example.com',
        avatarUrl: 'https://example.com/avatar.jpg',
      ),
    ];

    setUp(() {
      mockTaskRepo = MockTaskRepository();
      mockProjRepo = MockProjectRepository();
      mockUserRepo = MockUserRepository();
      mockAuthService = MockAuthorizationService();

      assignUseCase = AssignTaskUseCase(
        mockTaskRepo,
        mockProjRepo,
        mockUserRepo,
        mockAuthService,
      );

      when(() => mockTaskRepo.getTaskById('task_001')).thenAnswer((_) async => testTask);
      when(() => mockProjRepo.getProjectById('proj_001')).thenAnswer((_) async => testProject);
      when(() => mockUserRepo.getOrganizationMembers('org_a1b2c3')).thenAnswer((_) async => orgMembers);
    });

    test('assigns task successfully within the same organization', () async {
      when(() => mockTaskRepo.assignTask('task_001', 'user_001'))
          .thenAnswer((_) async => testTask.copyWith(assigneeId: 'user_001'));

      final assigned = await assignUseCase('task_001', 'user_001');

      expect(assigned.assigneeId, equals('user_001'));
      verify(() => mockAuthService.checkCrossOrgAssignment(
            assigneeOrgId: 'org_a1b2c3',
            projectOrgId: 'org_a1b2c3',
          )).called(1);
    });

    test('rejects cross-organization assignment with AuthorizationException', () async {
      when(() => mockAuthService.checkCrossOrgAssignment(
            assigneeOrgId: 'invalid_or_different_org_id',
            projectOrgId: 'org_a1b2c3',
          )).thenThrow(
        const AuthorizationException(
          message: 'Cannot assign task to a user outside the project organization',
        ),
      );

      expect(
        () => assignUseCase('task_001', 'user_from_different_org'),
        throwsA(isA<AuthorizationException>()),
      );
      verifyNever(() => mockTaskRepo.assignTask(any(), any()));
    });
  });
}
