import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/connectivity_provider.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/core/widgets/offline_banner.dart';
import 'package:taskflow/data/datasources/local_cache_data_source.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/models/models.dart';
import 'package:taskflow/data/repositories/project_repository_impl.dart';
import 'package:taskflow/data/repositories/task_repository_impl.dart';
import 'package:taskflow/debug/mock_scenario.dart';
import 'package:taskflow/debug/mock_scenario_controller.dart';
import 'package:taskflow/domain/repositories/auth_repository.dart';

class MockMockDataSource extends Mock implements MockDataSource {}
class MockAuthRepository extends Mock implements AuthRepository {}
class MockLocalCacheDataSource extends Mock implements LocalCacheDataSource {}

void main() {
  setUp(() {
    MockScenarioController.instance.reset();
  });

  group('38.01 & 38.02 — ConnectivityProvider & Notifier', () {
    test('default connectivity state is online and normal scenario', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(connectivityProvider), isTrue);
      expect(MockScenarioController.instance.currentScenario, MockScenario.normal);
    });

    test('setOnline(false) updates state and MockScenarioController to offline', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(connectivityProvider.notifier).setOnline(false);
      expect(container.read(connectivityProvider), isFalse);
      expect(MockScenarioController.instance.currentScenario, MockScenario.offline);

      container.read(connectivityProvider.notifier).setOnline(true);
      expect(container.read(connectivityProvider), isTrue);
      expect(MockScenarioController.instance.currentScenario, MockScenario.normal);
    });

    test('toggle() flips connectivity state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(connectivityProvider.notifier).toggle();
      expect(container.read(connectivityProvider), isFalse);

      container.read(connectivityProvider.notifier).toggle();
      expect(container.read(connectivityProvider), isTrue);
    });
  });

  group('38.03 & 38.04 — ProjectRepository Offline Fallback', () {
    late MockMockDataSource mockDataSource;
    late MockAuthRepository mockAuthRepository;
    late MockLocalCacheDataSource mockCache;
    late ProjectRepositoryImpl repository;

    final cachedProjectJson = {
      'id': 'proj_1',
      'org_id': 'org_1',
      'name': 'Cached Project',
      'description': 'Cached Desc',
      'task_count': 5,
      'status': 'active',
      'created_at': DateTime(2025, 1, 1).toIso8601String(),
    };

    setUp(() {
      mockDataSource = MockMockDataSource();
      mockAuthRepository = MockAuthRepository();
      mockCache = MockLocalCacheDataSource();
      repository = ProjectRepositoryImpl(mockDataSource, mockAuthRepository, mockCache);

      when(() => mockAuthRepository.ensureValidToken()).thenAnswer((_) async {});
    });

    test('returns cached projects when OfflineException is thrown and cache exists', () async {
      when(() => mockDataSource.getProjects()).thenThrow(const OfflineException(message: 'No internet'));
      when(() => mockCache.getCachedProjects('org_1')).thenReturn(
        CacheEntry(
          data: [cachedProjectJson],
          cachedAt: DateTime.now(),
        ),
      );

      final result = await repository.getProjects('org_1');

      expect(result.length, 1);
      expect(result.first.id, 'proj_1');
      expect(result.first.name, 'Cached Project');
    });

    test('rethrows OfflineException when no cached projects exist', () async {
      when(() => mockDataSource.getProjects()).thenThrow(const OfflineException(message: 'No internet'));
      when(() => mockCache.getCachedProjects('org_1')).thenReturn(null);

      expect(
        () => repository.getProjects('org_1'),
        throwsA(isA<OfflineException>()),
      );
    });
  });

  group('38.03 & 38.05 — TaskRepository Offline Fallback', () {
    late MockMockDataSource mockDataSource;
    late MockAuthRepository mockAuthRepository;
    late MockLocalCacheDataSource mockCache;
    late TaskRepositoryImpl repository;

    final cachedTaskJson = {
      'id': 't_1',
      'project_id': 'proj_1',
      'title': 'Cached Task',
      'description': 'Cached Desc',
      'status': 'todo',
      'priority': 'high',
      'assignee_id': 'user_1',
      'due_date': '2026-12-31',
      'created_at': DateTime(2025, 1, 1).toIso8601String(),
    };

    setUp(() {
      mockDataSource = MockMockDataSource();
      mockAuthRepository = MockAuthRepository();
      mockCache = MockLocalCacheDataSource();
      repository = TaskRepositoryImpl(mockDataSource, mockAuthRepository, mockCache);

      when(() => mockAuthRepository.ensureValidToken()).thenAnswer((_) async {});
    });

    test('returns cached tasks when OfflineException is thrown and cache exists', () async {
      when(() => mockDataSource.getTasks()).thenThrow(const OfflineException(message: 'No internet'));
      when(() => mockCache.getCachedTasks('proj_1')).thenReturn(
        CacheEntry(
          data: [cachedTaskJson],
          cachedAt: DateTime.now(),
        ),
      );

      final result = await repository.getTasksByProject('proj_1');

      expect(result.length, 1);
      expect(result.first.id, 't_1');
      expect(result.first.title, 'Cached Task');
    });

    test('rethrows OfflineException when no cached tasks exist', () async {
      when(() => mockDataSource.getTasks()).thenThrow(const OfflineException(message: 'No internet'));
      when(() => mockCache.getCachedTasks('proj_1')).thenReturn(null);

      expect(
        () => repository.getTasksByProject('proj_1'),
        throwsA(isA<OfflineException>()),
      );
    });
  });

  group('38.06 — OfflineBanner Widget', () {
    testWidgets('renders banner when connectivity is offline', (tester) async {
      final container = ProviderContainer(
        overrides: [
          connectivityProvider.overrideWith((ref) {
            final notifier = ConnectivityNotifier();
            notifier.setOnline(false);
            return notifier;
          }),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: OfflineBanner(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('offline_banner')), findsOneWidget);
      expect(find.text('You are offline. Showing cached data where available.'), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    });

    testWidgets('renders empty SizedBox when connectivity is online', (tester) async {
      final container = ProviderContainer(
        overrides: [
          connectivityProvider.overrideWith((ref) => ConnectivityNotifier()),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: OfflineBanner(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('offline_banner')), findsNothing);
      expect(find.text('You are offline. Showing cached data where available.'), findsNothing);
    });
  });
}
