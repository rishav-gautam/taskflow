import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/auth/authorization_service.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/repositories/repositories.dart';
import 'package:taskflow/domain/usecases/usecases.dart';

class MockAuthRepository extends Mock implements AuthRepository {}
class MockProjectRepository extends Mock implements ProjectRepository {}
class MockTaskRepository extends Mock implements TaskRepository {}
class MockUserRepository extends Mock implements UserRepository {}
class MockAuthorizationService extends Mock implements AuthorizationService {}

void main() {
  late MockAuthRepository mockAuthRepository;
  late MockProjectRepository mockProjectRepository;
  late MockTaskRepository mockTaskRepository;
  late MockUserRepository mockUserRepository;
  late MockAuthorizationService mockAuthorizationService;

  setUpAll(() {
    registerFallbackValue(Project(
      id: '',
      orgId: '',
      name: '',
      description: '',
      taskCount: 0,
      status: ProjectStatus.active,
      createdAt: DateTime.now(),
    ));

    registerFallbackValue(Task(
      id: '',
      projectId: '',
      title: '',
      description: '',
      status: TaskStatus.todo,
      priority: TaskPriority.low,
      dueDate: DateTime.now(),
      createdAt: DateTime.now(),
    ));
  });

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    mockProjectRepository = MockProjectRepository();
    mockTaskRepository = MockTaskRepository();
    mockUserRepository = MockUserRepository();
    mockAuthorizationService = MockAuthorizationService();
  });

  group('Authentication Use Cases', () {
    test('LoginUseCase delegates to repository login', () async {
      const user = User(id: 'u_1', name: 'Ava', email: 'ava@test.com', avatarUrl: '');
      when(() => mockAuthRepository.login('ava@test.com', 'pass'))
          .thenAnswer((_) async => user);

      final useCase = LoginUseCase(mockAuthRepository);
      final result = await useCase('ava@test.com', 'pass');

      expect(result, equals(user));
      verify(() => mockAuthRepository.login('ava@test.com', 'pass')).called(1);
    });

    test('LogoutUseCase delegates to repository logout', () async {
      when(() => mockAuthRepository.logout()).thenAnswer((_) async => {});

      final useCase = LogoutUseCase(mockAuthRepository);
      await useCase();

      verify(() => mockAuthRepository.logout()).called(1);
    });

    test('CheckSessionUseCase delegates to repository checkSession', () async {
      when(() => mockAuthRepository.checkSession()).thenAnswer((_) async => true);

      final useCase = CheckSessionUseCase(mockAuthRepository);
      final result = await useCase();

      expect(result, isTrue);
      verify(() => mockAuthRepository.checkSession()).called(1);
    });

    test('RefreshTokenUseCase delegates to repository refreshToken', () async {
      when(() => mockAuthRepository.refreshToken('ref_token'))
          .thenAnswer((_) async => 'new_access_token');

      final useCase = RefreshTokenUseCase(mockAuthRepository);
      final result = await useCase('ref_token');

      expect(result, equals('new_access_token'));
      verify(() => mockAuthRepository.refreshToken('ref_token')).called(1);
    });
  });

  group('Projects Use Cases', () {
    test('GetProjectsUseCase delegates to repository getProjects', () async {
      final projects = <Project>[];
      when(() => mockProjectRepository.getProjects('org_1'))
          .thenAnswer((_) async => projects);

      final useCase = GetProjectsUseCase(mockProjectRepository);
      final result = await useCase('org_1');

      expect(result, equals(projects));
      verify(() => mockProjectRepository.getProjects('org_1')).called(1);
    });

    test('GetProjectUseCase delegates to repository getProjectById', () async {
      final project = Project(
        id: 'p_1',
        orgId: 'org_1',
        name: 'Website',
        description: '',
        taskCount: 0,
        status: ProjectStatus.active,
        createdAt: DateTime.now(),
      );
      when(() => mockProjectRepository.getProjectById('p_1'))
          .thenAnswer((_) async => project);

      final useCase = GetProjectUseCase(mockProjectRepository);
      final result = await useCase('p_1');

      expect(result, equals(project));
      verify(() => mockProjectRepository.getProjectById('p_1')).called(1);
    });

    test('CreateProjectUseCase delegates to repository createProject', () async {
      final project = Project(
        id: 'p_1',
        orgId: 'org_1',
        name: 'Website',
        description: '',
        taskCount: 0,
        status: ProjectStatus.active,
        createdAt: DateTime.now(),
      );
      when(() => mockProjectRepository.createProject(any()))
          .thenAnswer((_) async => project);

      final useCase = CreateProjectUseCase(mockProjectRepository);
      final result = await useCase(project);

      expect(result, equals(project));
      verify(() => mockProjectRepository.createProject(project)).called(1);
    });

    test('UpdateProjectUseCase delegates to repository updateProject', () async {
      final project = Project(
        id: 'p_1',
        orgId: 'org_1',
        name: 'Website',
        description: '',
        taskCount: 0,
        status: ProjectStatus.active,
        createdAt: DateTime.now(),
      );
      when(() => mockProjectRepository.updateProject(any()))
          .thenAnswer((_) async => project);

      final useCase = UpdateProjectUseCase(mockProjectRepository);
      final result = await useCase(project);

      expect(result, equals(project));
      verify(() => mockProjectRepository.updateProject(project)).called(1);
    });

    test('DeleteProjectUseCase delegates to repository deleteProject after checks', () async {
      final project = Project(
        id: 'p_1',
        orgId: 'org_1',
        name: 'Project 1',
        description: '',
        taskCount: 0,
        status: ProjectStatus.active,
        createdAt: DateTime.now(),
      );
      when(() => mockProjectRepository.getProjectById('p_1')).thenAnswer((_) async => project);
      when(() => mockAuthorizationService.checkProjectDelete('org_1')).thenAnswer((_) async => {});
      when(() => mockProjectRepository.deleteProject('p_1')).thenAnswer((_) async => {});

      final useCase = DeleteProjectUseCase(mockProjectRepository, mockAuthorizationService);
      await useCase('p_1');

      verify(() => mockProjectRepository.getProjectById('p_1')).called(1);
      verify(() => mockAuthorizationService.checkProjectDelete('org_1')).called(1);
      verify(() => mockProjectRepository.deleteProject('p_1')).called(1);
    });
  });

  group('Tasks Use Cases', () {
    test('GetTasksUseCase delegates to repository getTasksByProject', () async {
      final tasks = <Task>[];
      when(() => mockTaskRepository.getTasksByProject('p_1'))
          .thenAnswer((_) async => tasks);

      final useCase = GetTasksUseCase(mockTaskRepository);
      final result = await useCase('p_1');

      expect(result, equals(tasks));
      verify(() => mockTaskRepository.getTasksByProject('p_1')).called(1);
    });

    test('GetTaskUseCase delegates to repository getTaskById', () async {
      final task = Task(
        id: 't_1',
        projectId: 'p_1',
        title: 'Figma',
        description: '',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        dueDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      when(() => mockTaskRepository.getTaskById('t_1'))
          .thenAnswer((_) async => task);

      final useCase = GetTaskUseCase(mockTaskRepository);
      final result = await useCase('t_1');

      expect(result, equals(task));
      verify(() => mockTaskRepository.getTaskById('t_1')).called(1);
    });

    test('CreateTaskUseCase delegates to repository createTask', () async {
      final task = Task(
        id: 't_1',
        projectId: 'p_1',
        title: 'Figma',
        description: '',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        dueDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      when(() => mockTaskRepository.createTask(any()))
          .thenAnswer((_) async => task);

      final useCase = CreateTaskUseCase(mockTaskRepository);
      final result = await useCase(task);

      expect(result, equals(task));
      verify(() => mockTaskRepository.createTask(task)).called(1);
    });

    test('UpdateTaskUseCase delegates to repository updateTask', () async {
      final task = Task(
        id: 't_1',
        projectId: 'p_1',
        title: 'Figma',
        description: '',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        dueDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      when(() => mockTaskRepository.updateTask(any()))
          .thenAnswer((_) async => task);

      final useCase = UpdateTaskUseCase(mockTaskRepository);
      final result = await useCase(task);

      expect(result, equals(task));
      verify(() => mockTaskRepository.updateTask(task)).called(1);
    });

    test('DeleteTaskUseCase delegates to repository deleteTask', () async {
      when(() => mockTaskRepository.deleteTask('t_1')).thenAnswer((_) async => {});

      final useCase = DeleteTaskUseCase(mockTaskRepository);
      await useCase('t_1');

      verify(() => mockTaskRepository.deleteTask('t_1')).called(1);
    });

    test('AssignTaskUseCase delegates to repository assignTask after checks', () async {
      final task = Task(
        id: 't_1',
        projectId: 'p_1',
        title: 'Figma',
        description: '',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        assigneeId: 'user_1',
        dueDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      final project = Project(
        id: 'p_1',
        orgId: 'org_1',
        name: 'Project 1',
        description: '',
        taskCount: 0,
        status: ProjectStatus.active,
        createdAt: DateTime.now(),
      );
      final user = User(
        id: 'user_1',
        name: 'User 1',
        email: 'user@test.com',
        avatarUrl: '',
      );

      when(() => mockTaskRepository.getTaskById('t_1')).thenAnswer((_) async => task);
      when(() => mockProjectRepository.getProjectById('p_1')).thenAnswer((_) async => project);
      when(() => mockUserRepository.getOrganizationMembers('org_1')).thenAnswer((_) async => [user]);
      when(() => mockAuthorizationService.checkCrossOrgAssignment(
        assigneeOrgId: 'org_1',
        projectOrgId: 'org_1',
      )).thenAnswer((_) => {});
      when(() => mockTaskRepository.assignTask('t_1', 'user_1')).thenAnswer((_) async => task);

      final useCase = AssignTaskUseCase(
        mockTaskRepository,
        mockProjectRepository,
        mockUserRepository,
        mockAuthorizationService,
      );
      final result = await useCase('t_1', 'user_1');

      expect(result.assigneeId, equals('user_1'));
      verify(() => mockTaskRepository.getTaskById('t_1')).called(1);
      verify(() => mockProjectRepository.getProjectById('p_1')).called(1);
      verify(() => mockUserRepository.getOrganizationMembers('org_1')).called(1);
      verify(() => mockAuthorizationService.checkCrossOrgAssignment(
        assigneeOrgId: 'org_1',
        projectOrgId: 'org_1',
      )).called(1);
      verify(() => mockTaskRepository.assignTask('t_1', 'user_1')).called(1);
    });

    test('36.06 — AssignTaskUseCase rejects cross-org assignment', () async {
      final task = Task(
        id: 't_1',
        projectId: 'p_1',
        title: 'Figma',
        description: '',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        assigneeId: null,
        dueDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      final project = Project(
        id: 'p_1',
        orgId: 'org_1',
        name: 'Project 1',
        description: '',
        taskCount: 0,
        status: ProjectStatus.active,
        createdAt: DateTime.now(),
      );

      // User from a different org — not in org_1's members list
      when(() => mockTaskRepository.getTaskById('t_1')).thenAnswer((_) async => task);
      when(() => mockProjectRepository.getProjectById('p_1')).thenAnswer((_) async => project);
      when(() => mockUserRepository.getOrganizationMembers('org_1')).thenAnswer((_) async => []);
      when(() => mockAuthorizationService.checkCrossOrgAssignment(
        assigneeOrgId: 'invalid_or_different_org_id',
        projectOrgId: 'org_1',
      )).thenThrow(const AuthorizationException(
        message: 'Cannot assign users from a different organization.',
      ));

      final useCase = AssignTaskUseCase(
        mockTaskRepository,
        mockProjectRepository,
        mockUserRepository,
        mockAuthorizationService,
      );

      expect(
        () => useCase('t_1', 'foreign_user_99'),
        throwsA(isA<AuthorizationException>()),
      );

      // Verify assignTask was never reached
      verifyNever(() => mockTaskRepository.assignTask(any(), any()));
    });

    test('UnassignTaskUseCase delegates to repository unassignTask', () async {
      final task = Task(
        id: 't_1',
        projectId: 'p_1',
        title: 'Figma',
        description: '',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        assigneeId: null,
        dueDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      when(() => mockTaskRepository.unassignTask('t_1'))
          .thenAnswer((_) async => task);

      final useCase = UnassignTaskUseCase(mockTaskRepository);
      final result = await useCase('t_1');

      expect(result.assigneeId, isNull);
      verify(() => mockTaskRepository.unassignTask('t_1')).called(1);
    });
  });

  group('Users Use Cases', () {
    test('GetOrganizationMembersUseCase delegates to repository getOrganizationMembers', () async {
      final members = <User>[];
      when(() => mockUserRepository.getOrganizationMembers('org_1'))
          .thenAnswer((_) async => members);

      final useCase = GetOrganizationMembersUseCase(mockUserRepository);
      final result = await useCase('org_1');

      expect(result, equals(members));
      verify(() => mockUserRepository.getOrganizationMembers('org_1')).called(1);
    });
  });
}
