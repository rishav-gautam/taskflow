import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/connectivity_provider.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/core/widgets/error_view.dart';
import 'package:taskflow/core/widgets/offline_banner.dart';
import 'package:taskflow/data/datasources/local_cache_data_source.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/repositories/project_repository_impl.dart';
import 'package:taskflow/data/repositories/task_repository_impl.dart';
import 'package:taskflow/domain/repositories/auth_repository.dart';

class MockMockDataSource extends Mock implements MockDataSource {}
class MockAuthRepository extends Mock implements AuthRepository {}
class MockLocalCacheDataSource extends Mock implements LocalCacheDataSource {}

class FakeConnectivityNotifier extends StateNotifier<bool> implements ConnectivityNotifier {
  FakeConnectivityNotifier(super.state);

  @override
  void setOnline(bool online) => state = online;

  @override
  void toggle() => state = !state;
}

void main() {
  group('52.01 & 52.04 — Offline Banner & Stale Indicators', () {
    testWidgets('renders offline banner when connectivity is false (offline)', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            connectivityProvider.overrideWith((ref) => FakeConnectivityNotifier(false)),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  OfflineBanner(),
                  Text('Content'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('You are offline. Showing cached data where available.'),
        findsOneWidget,
      );
    });

    testWidgets('hides offline banner when connectivity is true (online)', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            connectivityProvider.overrideWith((ref) => FakeConnectivityNotifier(true)),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  OfflineBanner(),
                  Text('Content'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('You are offline. Showing cached data where available.'),
        findsNothing,
      );
    });
  });

  group('52.02 & 52.03 — Cached Fallback for Projects & Tasks', () {
    late MockMockDataSource mockDataSource;
    late MockAuthRepository mockAuthRepo;
    late MockLocalCacheDataSource mockCache;
    late ProjectRepositoryImpl projectRepo;
    late TaskRepositoryImpl taskRepo;

    final cachedProjectMaps = [
      {
        'id': 'p_cached',
        'org_id': 'org_1',
        'name': 'Cached Project',
        'description': 'From local storage',
        'status': 'active',
        'task_count': 1,
        'created_at': '2025-01-01T00:00:00.000Z',
      },
    ];

    final cachedTaskMaps = [
      {
        'id': 't_cached',
        'project_id': 'p_cached',
        'title': 'Cached Task',
        'description': 'From local storage',
        'status': 'todo',
        'priority': 'high',
        'due_date': '2025-12-31T00:00:00.000Z',
        'created_at': '2025-01-01T00:00:00.000Z',
      },
    ];

    setUp(() {
      mockDataSource = MockMockDataSource();
      mockAuthRepo = MockAuthRepository();
      mockCache = MockLocalCacheDataSource();

      when(() => mockAuthRepo.ensureValidToken()).thenAnswer((_) async {});

      projectRepo = ProjectRepositoryImpl(mockDataSource, mockAuthRepo, mockCache);
      taskRepo = TaskRepositoryImpl(mockDataSource, mockAuthRepo, mockCache);
    });

    test('project repository falls back to cache on OfflineException', () async {
      when(() => mockDataSource.getProjects())
          .thenThrow(const OfflineException(message: 'Network offline'));
      when(() => mockCache.getCachedProjects('org_1')).thenReturn(
        CacheEntry(
          data: cachedProjectMaps,
          cachedAt: DateTime(2026, 1, 1),
        ),
      );

      final projects = await projectRepo.getProjects('org_1');

      expect(projects.length, equals(1));
      expect(projects.first.id, equals('p_cached'));
      expect(projects.first.name, equals('Cached Project'));
      verify(() => mockCache.getCachedProjects('org_1')).called(1);
    });

    test('task repository falls back to cache on OfflineException', () async {
      when(() => mockDataSource.getTasks())
          .thenThrow(const OfflineException(message: 'Network offline'));
      when(() => mockCache.getCachedTasks('p_cached')).thenReturn(
        CacheEntry(
          data: cachedTaskMaps,
          cachedAt: DateTime(2026, 1, 1),
        ),
      );

      final tasks = await taskRepo.getTasksByProject('p_cached');

      expect(tasks.length, equals(1));
      expect(tasks.first.id, equals('t_cached'));
      expect(tasks.first.title, equals('Cached Task'));
      verify(() => mockCache.getCachedTasks('p_cached')).called(1);
    });
  });

  group('52.05 — 52.07 — Error Types (404, Timeout, Validation)', () {
    test('NotFoundException formats message and codes accurately', () {
      const exception = NotFoundException(
        message: 'Task not found',
        resourceType: 'Task',
        resourceId: 't_999',
      );
      expect(exception.message, equals('Task not found'));
      expect(exception.code, equals('NOT_FOUND'));
      expect(exception.resourceType, equals('Task'));
      expect(exception.resourceId, equals('t_999'));
    });

    test('AppTimeoutException formats timeout code accurately', () {
      const exception = AppTimeoutException(
        message: 'Connection timed out. Please try again.',
      );
      expect(exception.message, equals('Connection timed out. Please try again.'));
      expect(exception.code, equals('TIMEOUT'));
    });

    test('ValidationException preserves field-level error mapping', () {
      const exception = ValidationException(
        message: 'Validation failed',
        fieldErrors: {
          'title': 'Title cannot be empty',
          'dueDate': 'Due date must be in the future',
        },
      );
      expect(exception.message, equals('Validation failed'));
      expect(exception.fieldErrors?['title'], equals('Title cannot be empty'));
      expect(exception.fieldErrors?['dueDate'], equals('Due date must be in the future'));
    });
  });

  group('52.08 — ErrorView Retry Action', () {
    testWidgets('triggers onRetry callback when Retry button is tapped', (tester) async {
      var retryCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorView(
              message: 'Failed to load data',
              onRetry: () => retryCalled = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Failed to load data'), findsOneWidget);
      final retryBtn = find.widgetWithText(ElevatedButton, 'Retry');
      expect(retryBtn, findsOneWidget);

      await tester.tap(retryBtn);
      await tester.pumpAndSettle();

      expect(retryCalled, isTrue);
    });
  });
}
