import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/auth/authorization_service.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/data/datasources/local_cache_data_source.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/data/repositories/project_repository_impl.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/repositories/auth_repository.dart';
import 'package:taskflow/domain/repositories/project_repository.dart';
import 'package:taskflow/domain/repositories/task_repository.dart';
import 'package:taskflow/domain/repositories/user_repository.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/project/presentation/project_details_screen.dart';
import 'package:taskflow/features/projects/presentation/project_list_page.dart';

class MockSecureStorage extends Mock implements SecureStorage {}
class MockAuthRepository extends Mock implements AuthRepository {}
class MockProjectRepository extends Mock implements ProjectRepository {}
class MockTaskRepository extends Mock implements TaskRepository {}
class MockUserRepository extends Mock implements UserRepository {}
class MockAuthorizationService extends Mock implements AuthorizationService {}
class MockLocalCacheDataSource extends Mock implements LocalCacheDataSource {}

void main() {
  late String rawJson;

  setUpAll(() {
    rawJson = File('mock-data.json').readAsStringSync();
  });

  group('49.01 — Project Repository & 49.02 — Organization Filtering', () {
    late MockDataSourceImpl dataSource;
    late MockAuthRepository mockAuthRepo;
    late MockLocalCacheDataSource mockCache;
    late ProjectRepositoryImpl repository;

    setUp(() async {
      dataSource = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
      await dataSource.initialize();
      mockAuthRepo = MockAuthRepository();
      when(() => mockAuthRepo.ensureValidToken()).thenAnswer((_) async {});
      mockCache = MockLocalCacheDataSource();
      when(() => mockCache.cacheProjects(any(), any())).thenAnswer((_) async {});

      repository = ProjectRepositoryImpl(dataSource, mockAuthRepo, mockCache);
    });

    test('getProjects only returns projects matching active org_id', () async {
      final projects = await repository.getProjects('org_a1b2c3');
      expect(projects, isNotEmpty);
      for (final p in projects) {
        expect(p.orgId, equals('org_a1b2c3'));
      }

      final emptyOrgProjects = await repository.getProjects('non_existent_org');
      expect(emptyOrgProjects, isEmpty);
    });

    test('getProjectById returns mapped project entity or throws NotFoundException', () async {
      final project = await repository.getProjectById('proj_1001');
      expect(project.id, equals('proj_1001'));
      expect(project.name, equals('Website Relaunch'));

      expect(
        () => repository.getProjectById('non_existent_proj'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('49.03 — Project CRUD Lifecycle', () {
    late MockDataSourceImpl dataSource;
    late MockAuthRepository mockAuthRepo;
    late MockLocalCacheDataSource mockCache;
    late ProjectRepositoryImpl repository;

    setUp(() async {
      dataSource = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
      await dataSource.initialize();
      mockAuthRepo = MockAuthRepository();
      when(() => mockAuthRepo.ensureValidToken()).thenAnswer((_) async {});
      mockCache = MockLocalCacheDataSource();
      when(() => mockCache.cacheProjects(any(), any())).thenAnswer((_) async {});

      repository = ProjectRepositoryImpl(dataSource, mockAuthRepo, mockCache);
    });

    test('creates, updates, and deletes project successfully', () async {
      final newProject = Project(
        id: 'proj_new_lifecycle',
        orgId: 'org_a1b2c3',
        name: 'Autonomous Agent Platform',
        description: 'Building AI agents',
        taskCount: 0,
        status: ProjectStatus.active,
        createdAt: DateTime(2025, 1, 1),
      );

      final created = await repository.createProject(newProject);
      expect(created.id, equals('proj_new_lifecycle'));
      expect(created.name, equals('Autonomous Agent Platform'));
      expect(created.status, equals(ProjectStatus.active));

      final updated = await repository.updateProject(
        created.copyWith(
          name: 'Autonomous Agent Platform v2',
          status: ProjectStatus.completed,
        ),
      );
      expect(updated.name, equals('Autonomous Agent Platform v2'));
      expect(updated.status, equals(ProjectStatus.completed));

      await repository.deleteProject(created.id);

      expect(
        () => repository.getProjectById(created.id),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('49.04 — Role Authorization Checks on Project Deletion', () {
    late MockProjectRepository mockProjRepo;
    late MockAuthorizationService mockAuthService;
    late DeleteProjectUseCase deleteUseCase;

    final sampleProject = Project(
      id: 'proj_001',
      orgId: 'org_1',
      name: 'Sample Project',
      description: 'Sample description',
      status: ProjectStatus.active,
      taskCount: 0,
      createdAt: DateTime(2025, 1, 1),
    );

    setUp(() {
      mockProjRepo = MockProjectRepository();
      mockAuthService = MockAuthorizationService();
      deleteUseCase = DeleteProjectUseCase(mockProjRepo, mockAuthService);
      when(() => mockProjRepo.getProjectById('proj_001')).thenAnswer((_) async => sampleProject);
    });

    test('admin user successfully executes DeleteProjectUseCase', () async {
      when(() => mockAuthService.checkProjectDelete('org_1')).thenAnswer((_) async {});
      when(() => mockProjRepo.deleteProject('proj_001')).thenAnswer((_) async {});

      await deleteUseCase('proj_001');

      verify(() => mockAuthService.checkProjectDelete('org_1')).called(1);
      verify(() => mockProjRepo.deleteProject('proj_001')).called(1);
    });

    test('non-admin user gets rejected with AuthorizationException', () async {
      when(() => mockAuthService.checkProjectDelete('org_1'))
          .thenThrow(const AuthorizationException(message: 'Admin privileges required'));

      expect(
        () => deleteUseCase('proj_001'),
        throwsA(isA<AuthorizationException>()),
      );
      verifyNever(() => mockProjRepo.deleteProject(any()));
    });
  });

  group('49.05 — Project List Screen States', () {
    late MockProjectRepository mockProjRepo;
    late MockSecureStorage mockStorage;

    final testProjects = [
      Project(
        id: 'p1',
        orgId: 'org_1',
        name: 'Website Redesign',
        description: 'Full redesign',
        status: ProjectStatus.active,
        taskCount: 4,
        createdAt: DateTime(2025, 1, 1),
      ),
    ];

    setUp(() {
      mockProjRepo = MockProjectRepository();
      mockStorage = MockSecureStorage();

      when(() => mockStorage.getSessionMetadata()).thenAnswer(
        (_) async => {
          'user_id': 'u1',
          'org_id': 'org_1',
          'role': 'org_admin',
        },
      );
    });

    testWidgets('renders project card on success state', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      when(() => mockProjRepo.getProjects('org_1')).thenAnswer((_) async => testProjects);

      final container = ProviderContainer(
        overrides: [
          projectRepositoryProvider.overrideWithValue(mockProjRepo),
          secureStorageProvider.overrideWithValue(mockStorage),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProjectListPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Website Redesign'), findsOneWidget);
    });

    testWidgets('renders empty view when project list is empty', (tester) async {
      when(() => mockProjRepo.getProjects('org_1')).thenAnswer((_) async => []);

      final container = ProviderContainer(
        overrides: [
          projectRepositoryProvider.overrideWithValue(mockProjRepo),
          secureStorageProvider.overrideWithValue(mockStorage),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProjectListPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No projects yet'), findsOneWidget);
    });

    testWidgets('renders error view when repository throws', (tester) async {
      when(() => mockProjRepo.getProjects('org_1'))
          .thenThrow(const UnknownAppException(message: 'Failed to connect to database'));

      final container = ProviderContainer(
        overrides: [
          projectRepositoryProvider.overrideWithValue(mockProjRepo),
          secureStorageProvider.overrideWithValue(mockStorage),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProjectListPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong'), findsOneWidget);
    });
  });

  group('49.06 — Project Detail Screen', () {
    late MockProjectRepository mockProjRepo;
    late MockTaskRepository mockTaskRepo;
    late MockAuthorizationService mockAuthService;

    final testProject = Project(
      id: 'proj_001',
      orgId: 'org_1',
      name: 'Design System Migration',
      description: 'Migrating legacy tokens',
      status: ProjectStatus.active,
      taskCount: 3,
      createdAt: DateTime(2025, 1, 1),
    );

    setUp(() {
      mockProjRepo = MockProjectRepository();
      mockTaskRepo = MockTaskRepository();
      mockAuthService = MockAuthorizationService();

      when(() => mockAuthService.checkAdmin()).thenAnswer((_) async {});
      when(() => mockProjRepo.getProjectById('proj_001')).thenAnswer((_) async => testProject);
      when(() => mockTaskRepo.getTasksByProject('proj_001')).thenAnswer((_) async => []);
    });

    testWidgets('renders project header and metadata', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          projectRepositoryProvider.overrideWithValue(mockProjRepo),
          taskRepositoryProvider.overrideWithValue(mockTaskRepo),
          authorizationServiceProvider.overrideWithValue(mockAuthService),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProjectDetailsScreen(id: 'proj_001'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Design System Migration'), findsOneWidget);
      expect(find.text('Migrating legacy tokens'), findsOneWidget);
    });

    testWidgets('renders error view when project is not found', (tester) async {
      when(() => mockProjRepo.getProjectById('missing_proj'))
          .thenThrow(const NotFoundException(message: 'Project not found'));
      when(() => mockTaskRepo.getTasksByProject('missing_proj')).thenAnswer((_) async => []);

      final container = ProviderContainer(
        overrides: [
          projectRepositoryProvider.overrideWithValue(mockProjRepo),
          taskRepositoryProvider.overrideWithValue(mockTaskRepo),
          authorizationServiceProvider.overrideWithValue(mockAuthService),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProjectDetailsScreen(id: 'missing_proj'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Failed to load project'), findsOneWidget);
    });
  });
}
