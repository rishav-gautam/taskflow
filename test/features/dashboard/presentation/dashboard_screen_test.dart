import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/repositories/project_repository.dart';
import 'package:taskflow/domain/repositories/task_repository.dart';
import 'package:taskflow/features/dashboard/domain/dashboard_summary.dart';
import 'package:taskflow/features/dashboard/presentation/dashboard_screen.dart';
import 'package:taskflow/features/dashboard/state/dashboard_notifier.dart';
import 'package:taskflow/features/dashboard/state/dashboard_state.dart';

class MockProjectRepository extends Mock implements ProjectRepository {}
class MockTaskRepository extends Mock implements TaskRepository {}
class MockSecureStorage extends Mock implements SecureStorage {}

void main() {
  late MockProjectRepository mockProjectRepo;
  late MockTaskRepository mockTaskRepo;
  late MockSecureStorage mockSecureStorage;

  final now = DateTime.now();
  final yesterday = now.subtract(const Duration(days: 1));

  final testProject = Project(
    id: 'p_1',
    orgId: 'org_1',
    name: 'Dashboard Test Project',
    description: 'A test project for dashboard',
    taskCount: 2,
    status: ProjectStatus.active,
    createdAt: DateTime(2025, 1, 1),
  );

  final testTask = Task(
    id: 't_1',
    projectId: 'p_1',
    title: 'Urgent Dashboard Task',
    description: 'A test task for dashboard',
    status: TaskStatus.inProgress,
    priority: TaskPriority.urgent,
    assigneeId: 'user_1',
    dueDate: yesterday,
    createdAt: DateTime(2025, 1, 1),
  );

  final sampleSummary = DashboardSummary(
    projectCount: 1,
    totalTaskCount: 2,
    myTaskCount: 1,
    completedTaskCount: 0,
    overdueTaskCount: 1,
    recentProjects: [testProject],
    myTasks: [testTask],
    overdueTasks: [testTask],
  );

  void setLargeViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  setUp(() {
    mockProjectRepo = MockProjectRepository();
    mockTaskRepo = MockTaskRepository();
    mockSecureStorage = MockSecureStorage();

    when(() => mockSecureStorage.getSessionMetadata()).thenAnswer(
      (_) async => {
        'user_id': 'user_1',
        'org_id': 'org_1',
        'role': 'admin',
      },
    );
    when(() => mockProjectRepo.getProjects('org_1')).thenAnswer((_) async => [testProject]);
    when(() => mockTaskRepo.getTasksByProject('p_1')).thenAnswer((_) async => [testTask]);
  });

  Widget buildScreen(ProviderContainer container) {
    return UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        home: DashboardScreen(),
      ),
    );
  }

  group('40.07 — DashboardScreen Widget Tests', () {
    testWidgets('renders all metrics, overdue banner, projects, and my tasks', (tester) async {
      setLargeViewport(tester);

      final container = ProviderContainer(
        overrides: [
          dashboardNotifierProvider.overrideWith((ref) {
            final notifier = DashboardNotifier(
              projectRepository: mockProjectRepo,
              taskRepository: mockTaskRepo,
              secureStorage: mockSecureStorage,
            );
            notifier.state = DashboardState.success(sampleSummary);
            return notifier;
          }),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Workspace Overview'), findsOneWidget);

      // Metrics
      expect(find.byKey(const Key('metric_projects')), findsOneWidget);
      expect(find.byKey(const Key('metric_tasks')), findsOneWidget);
      expect(find.byKey(const Key('metric_my_tasks')), findsOneWidget);
      expect(find.byKey(const Key('metric_completed')), findsOneWidget);
      expect(find.byKey(const Key('metric_overdue')), findsOneWidget);

      // Overdue alert banner
      expect(find.byKey(const Key('overdue_alert_banner')), findsOneWidget);
      expect(find.text('1 task is overdue! Action required.'), findsOneWidget);

      // Project and task items
      expect(find.text('Dashboard Test Project'), findsOneWidget);
      expect(find.text('Urgent Dashboard Task'), findsOneWidget);
    });

    testWidgets('renders error view with retry button on failure', (tester) async {
      setLargeViewport(tester);

      final container = ProviderContainer(
        overrides: [
          dashboardNotifierProvider.overrideWith((ref) {
            final notifier = DashboardNotifier(
              projectRepository: mockProjectRepo,
              taskRepository: mockTaskRepo,
              secureStorage: mockSecureStorage,
            );
            notifier.state = const DashboardState.error('Network unreachable');
            return notifier;
          }),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      expect(find.text('Failed to load dashboard'), findsOneWidget);
      expect(find.text('Network unreachable'), findsOneWidget);
      expect(find.byKey(const Key('dashboard_retry_button')), findsOneWidget);
    });

    testWidgets('tapping refresh button invokes notifier refresh', (tester) async {
      setLargeViewport(tester);

      final container = ProviderContainer(
        overrides: [
          dashboardNotifierProvider.overrideWith((ref) {
            final notifier = DashboardNotifier(
              projectRepository: mockProjectRepo,
              taskRepository: mockTaskRepo,
              secureStorage: mockSecureStorage,
            );
            notifier.state = DashboardState.success(sampleSummary);
            return notifier;
          }),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('dashboard_refresh_button')));
      await tester.pumpAndSettle();

      verify(() => mockProjectRepo.getProjects('org_1')).called(1);
    });
  });
}
