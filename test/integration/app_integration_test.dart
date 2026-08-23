import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/auth/authorization_service.dart';
import 'package:taskflow/core/di/connectivity_provider.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/core/utils/clock.dart';
import 'package:taskflow/core/widgets/widgets.dart';
import 'package:taskflow/data/datasources/local_cache_data_source.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/data/repositories/auth_repository_impl.dart';
import 'package:taskflow/data/repositories/project_repository_impl.dart';
import 'package:taskflow/data/repositories/task_repository_impl.dart';
import 'package:taskflow/data/repositories/user_repository_impl.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/repositories/notification_repository.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/auth/presentation/login_screen.dart';
import 'package:taskflow/features/auth/state/auth_notifier.dart';
import 'package:taskflow/features/auth/state/auth_state.dart';
import 'package:taskflow/features/project/presentation/project_details_screen.dart';
import 'package:taskflow/features/projects/presentation/project_list_page.dart';

class FakeClock implements Clock {
  DateTime _now;
  FakeClock([DateTime? now]) : _now = now ?? DateTime(2026, 8, 23, 12, 0, 0);

  @override
  DateTime now() => _now;

  void advance(Duration duration) => _now = _now.add(duration);
}

class FakeSecureStorage implements SecureStorage {
  final Map<String, String> _data = {};

  @override
  Future<void> saveAccessToken(String token, DateTime expiresAt) async {
    _data['access_token'] = token;
    _data['access_token_expires_at'] = expiresAt.toIso8601String();
  }

  @override
  Future<String?> getAccessToken() async => _data['access_token'];

  @override
  Future<DateTime?> getAccessTokenExpiresAt() async {
    final raw = _data['access_token_expires_at'];
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> saveRefreshToken(String token, DateTime expiresAt) async {
    _data['refresh_token'] = token;
    _data['refresh_token_expires_at'] = expiresAt.toIso8601String();
  }

  @override
  Future<String?> getRefreshToken() async => _data['refresh_token'];

  @override
  Future<DateTime?> getRefreshTokenExpiresAt() async {
    final raw = _data['refresh_token_expires_at'];
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> saveSessionMetadata({
    required String userId,
    required String orgId,
    required String role,
  }) async {
    _data['user_id'] = userId;
    _data['org_id'] = orgId;
    _data['role'] = role;
  }

  @override
  Future<Map<String, String>?> getSessionMetadata() async {
    final userId = _data['user_id'];
    final orgId = _data['org_id'];
    final role = _data['role'];
    if (userId == null || orgId == null || role == null) return null;
    return {'user_id': userId, 'org_id': orgId, 'role': role};
  }

  @override
  Future<void> clearSession() async {
    _data.clear();
  }

  @override
  Future<void> saveThemeMode(String mode) async {
    _data['theme_mode'] = mode;
  }

  @override
  Future<String?> getThemeMode() async => _data['theme_mode'];
}

class FakeLocalCacheDataSource implements LocalCacheDataSource {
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
    _projects[orgId] = data;
  }

  @override
  CacheEntry<List<Map<String, dynamic>>>? getCachedProjects(String orgId) {
    final data = _projects[orgId];
    if (data == null) return null;
    return CacheEntry(data: data, cachedAt: DateTime.now());
  }

  @override
  Future<void> cacheTasks(String projectId, List<Map<String, dynamic>> data) async {
    _tasks[projectId] = data;
  }

  @override
  CacheEntry<List<Map<String, dynamic>>>? getCachedTasks(String projectId) {
    final data = _tasks[projectId];
    if (data == null) return null;
    return CacheEntry(data: data, cachedAt: DateTime.now());
  }
}

class FakeConnectivityNotifier extends StateNotifier<bool> implements ConnectivityNotifier {
  FakeConnectivityNotifier(super.state);

  @override
  void setOnline(bool online) => state = online;

  @override
  void toggle() => state = !state;
}

class MockNotificationRepository extends Mock implements NotificationRepository {}

void main() {
  late String rawJson;

  setUpAll(() {
    rawJson = File('mock-data.json').readAsStringSync();
  });

  group('53.01 — Login Flow (Splash -> Login -> Home)', () {
    testWidgets('user signs in with valid credentials and transitions to authenticated state', (tester) async {
      final dataSource = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
      await dataSource.initialize();
      final secureStorage = FakeSecureStorage();
      final clock = FakeClock();
      final authRepo = AuthRepositoryImpl(dataSource, secureStorage, clock);
      final userRepo = UserRepositoryImpl(dataSource, authRepo);

      final loginUseCase = LoginUseCase(authRepo);
      final logoutUseCase = LogoutUseCase(authRepo);
      final checkSessionUseCase = CheckSessionUseCase(authRepo);

      final authNotifier = AuthNotifier(
        loginUseCase: loginUseCase,
        logoutUseCase: logoutUseCase,
        checkSessionUseCase: checkSessionUseCase,
        userRepository: userRepo,
        secureStorage: secureStorage,
      );

      final container = ProviderContainer(
        overrides: [
          authNotifierProvider.overrideWith((ref) => authNotifier),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'ava.admin@nimbusdigital.test');
      await tester.enterText(fields.last, 'Password123!');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(authNotifier.state, isA<AuthState>());
      expect(
        authNotifier.state.maybeWhen(
          authenticated: (u) => u.email,
          orElse: () => null,
        ),
        equals('ava.admin@nimbusdigital.test'),
      );
    });
  });

  group('53.02 — Project Listing Flow', () {
    testWidgets('loads and renders project list with real mock repository', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final dataSource = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
      await dataSource.initialize();
      final secureStorage = FakeSecureStorage();
      final clock = FakeClock();
      final cache = FakeLocalCacheDataSource();
      final authRepo = AuthRepositoryImpl(dataSource, secureStorage, clock);
      await authRepo.login('ava.admin@nimbusdigital.test', 'Password123!');

      final projectRepo = ProjectRepositoryImpl(dataSource, authRepo, cache);
      final taskRepo = TaskRepositoryImpl(dataSource, authRepo, cache);
      final userRepo = UserRepositoryImpl(dataSource, authRepo);
      final authService = AuthorizationService(secureStorage);

      final mockNotificationRepo = MockNotificationRepository();
      when(() => mockNotificationRepo.getNotifications(any())).thenAnswer((_) async => []);

      final container = ProviderContainer(
        overrides: [
          projectRepositoryProvider.overrideWithValue(projectRepo),
          taskRepositoryProvider.overrideWithValue(taskRepo),
          userRepositoryProvider.overrideWithValue(userRepo),
          authorizationServiceProvider.overrideWithValue(authService),
          secureStorageProvider.overrideWithValue(secureStorage),
          notificationRepositoryProvider.overrideWithValue(mockNotificationRepo),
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

      expect(find.text('Website Relaunch'), findsOneWidget);
    });
  });

  group('53.03 — Task Listing Flow', () {
    testWidgets('loads and renders task details for a selected project', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final dataSource = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
      await dataSource.initialize();
      final secureStorage = FakeSecureStorage();
      final clock = FakeClock();
      final cache = FakeLocalCacheDataSource();
      final authRepo = AuthRepositoryImpl(dataSource, secureStorage, clock);
      await authRepo.login('ava.admin@nimbusdigital.test', 'Password123!');

      final projectRepo = ProjectRepositoryImpl(dataSource, authRepo, cache);
      final taskRepo = TaskRepositoryImpl(dataSource, authRepo, cache);
      final userRepo = UserRepositoryImpl(dataSource, authRepo);
      final authService = AuthorizationService(secureStorage);
      final mockNotificationRepo = MockNotificationRepository();
      when(() => mockNotificationRepo.getNotifications(any())).thenAnswer((_) async => []);

      final container = ProviderContainer(
        overrides: [
          projectRepositoryProvider.overrideWithValue(projectRepo),
          taskRepositoryProvider.overrideWithValue(taskRepo),
          userRepositoryProvider.overrideWithValue(userRepo),
          authorizationServiceProvider.overrideWithValue(authService),
          secureStorageProvider.overrideWithValue(secureStorage),
          notificationRepositoryProvider.overrideWithValue(mockNotificationRepo),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProjectDetailsScreen(id: 'proj_1001'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Website Relaunch'), findsOneWidget);
    });
  });

  group('53.04 — 53.07 — Task CRUD, Assignment, & Status/Priority Updates', () {
    test('end-to-end task lifecycle: create, assign, update status, and delete', () async {
      final dataSource = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
      await dataSource.initialize();
      final secureStorage = FakeSecureStorage();
      final clock = FakeClock();
      final cache = FakeLocalCacheDataSource();
      final authRepo = AuthRepositoryImpl(dataSource, secureStorage, clock);
      await authRepo.login('ava.admin@nimbusdigital.test', 'Password123!');

      final projectRepo = ProjectRepositoryImpl(dataSource, authRepo, cache);
      final taskRepo = TaskRepositoryImpl(dataSource, authRepo, cache);
      final userRepo = UserRepositoryImpl(dataSource, authRepo);
      final authService = AuthorizationService(secureStorage);

      final createTaskUseCase = CreateTaskUseCase(taskRepo);
      final assignTaskUseCase = AssignTaskUseCase(taskRepo, projectRepo, userRepo, authService);
      final updateTaskUseCase = UpdateTaskUseCase(taskRepo);
      final deleteTaskUseCase = DeleteTaskUseCase(taskRepo);

      // 1. Create task
      final newTask = Task(
        id: 'task_integration_1',
        projectId: 'proj_1001',
        title: 'Integration Test Task',
        description: 'End-to-end testing',
        status: TaskStatus.todo,
        priority: TaskPriority.high,
        dueDate: DateTime(2026, 12, 31),
        createdAt: DateTime(2026, 1, 1),
      );
      final created = await createTaskUseCase(newTask);
      expect(created.id, equals('task_integration_1'));

      // 2. Assign task
      final assigned = await assignTaskUseCase('task_integration_1', 'user_001');
      expect(assigned.assigneeId, equals('user_001'));

      // 3. Update status and priority
      final updated = await updateTaskUseCase(
        assigned.copyWith(
          status: TaskStatus.done,
          priority: TaskPriority.urgent,
        ),
      );
      expect(updated.status, equals(TaskStatus.done));
      expect(updated.priority, equals(TaskPriority.urgent));

      // 4. Delete task
      await deleteTaskUseCase('task_integration_1');
      expect(
        () => taskRepo.getTaskById('task_integration_1'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('53.08 — Member Authorization Flow', () {
    test('non-admin member is rejected from deleting projects', () async {
      final dataSource = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
      await dataSource.initialize();
      final secureStorage = FakeSecureStorage();
      final clock = FakeClock();
      final cache = FakeLocalCacheDataSource();
      final authRepo = AuthRepositoryImpl(dataSource, secureStorage, clock);

      // Log in as developer/member (user_002)
      await authRepo.login('marcus.member@nimbusdigital.test', 'Password123!');

      final projectRepo = ProjectRepositoryImpl(dataSource, authRepo, cache);
      final authService = AuthorizationService(secureStorage);
      final deleteProjectUseCase = DeleteProjectUseCase(projectRepo, authService);

      expect(
        () => deleteProjectUseCase('proj_1001'),
        throwsA(isA<AuthorizationException>()),
      );
    });
  });

  group('53.09 — 53.11 — Offline, Error Recovery, and Logout Flows', () {
    testWidgets('offline banner displays and logout clears session', (tester) async {
      final dataSource = MockDataSourceImpl(rawJsonData: rawJson, enableDelay: false);
      await dataSource.initialize();
      final secureStorage = FakeSecureStorage();
      final clock = FakeClock();
      final authRepo = AuthRepositoryImpl(dataSource, secureStorage, clock);
      await authRepo.login('ava.admin@nimbusdigital.test', 'Password123!');

      expect(await secureStorage.getAccessToken(), isNotNull);

      final userRepo = UserRepositoryImpl(dataSource, authRepo);
      final loginUseCase = LoginUseCase(authRepo);
      final logoutUseCase = LogoutUseCase(authRepo);
      final checkSessionUseCase = CheckSessionUseCase(authRepo);

      final authNotifier = AuthNotifier(
        loginUseCase: loginUseCase,
        logoutUseCase: logoutUseCase,
        checkSessionUseCase: checkSessionUseCase,
        userRepository: userRepo,
        secureStorage: secureStorage,
      );

      final container = ProviderContainer(
        overrides: [
          authNotifierProvider.overrideWith((ref) => authNotifier),
          connectivityProvider.overrideWith((ref) => FakeConnectivityNotifier(false)),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  OfflineBanner(),
                  Text('Dashboard'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('You are offline. Showing cached data where available.'), findsOneWidget);

      // Perform Logout
      await authNotifier.logout();
      expect(authNotifier.state, equals(const AuthState.unauthenticated()));
      expect(await secureStorage.getAccessToken(), isNull);
    });
  });
}
