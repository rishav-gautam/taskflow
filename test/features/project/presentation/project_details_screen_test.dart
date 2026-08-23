import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/auth/authorization_service.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/project/presentation/project_details_screen.dart';
import 'package:taskflow/features/project/presentation/widgets/project_header.dart';
import 'package:taskflow/features/project/presentation/widgets/project_task_tile.dart';
import 'package:taskflow/features/project/presentation/widgets/task_summary_strip.dart';
import 'package:taskflow/features/project/state/project_tasks_notifier.dart';
import 'package:taskflow/features/project/state/project_tasks_state.dart';
import 'package:taskflow/features/projects/state/project_notifier.dart';

// ---------------------------------------------------------------------------
// Mocks & Stubs
// ---------------------------------------------------------------------------

class MockGetProjectUseCase extends Mock implements GetProjectUseCase {}

class MockGetTasksUseCase extends Mock implements GetTasksUseCase {}

class MockDeleteProjectUseCase extends Mock implements DeleteProjectUseCase {}

class MockGetProjectsUseCase extends Mock implements GetProjectsUseCase {}

class MockCreateProjectUseCase extends Mock implements CreateProjectUseCase {}

class MockUpdateProjectUseCase extends Mock implements UpdateProjectUseCase {}

/// Stub AuthorizationService simulating a non-admin user.
class _NoopAuthService extends Fake implements AuthorizationService {
  @override
  Future<void> checkAdmin() async => throw Exception('not admin');
}

/// Stub AuthorizationService simulating an admin user.
class _AdminAuthService extends Fake implements AuthorizationService {
  @override
  Future<void> checkAdmin() async {}

  @override
  Future<void> checkProjectDelete(String orgId) async {}
}

/// Stub ProjectNotifier to capture project list refresh events.
class _NoopProjectNotifier extends ProjectNotifier {
  _NoopProjectNotifier()
      : super(
          getProjectsUseCase: MockGetProjectsUseCase(),
          createProjectUseCase: MockCreateProjectUseCase(),
          updateProjectUseCase: MockUpdateProjectUseCase(),
          deleteProjectUseCase: MockDeleteProjectUseCase(),
          orgId: 'org_1',
        );

  int refreshCount = 0;

  @override
  Future<void> loadProjects() async {}

  @override
  Future<void> refreshProjects() async {
    refreshCount++;
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

const _projectId = 'p_1';

Project _project({
  String name = 'Design System',
  String description = 'Shared visual language.',
  ProjectStatus status = ProjectStatus.active,
}) =>
    Project(
      id: _projectId,
      orgId: 'org_1',
      name: name,
      description: description,
      taskCount: 3,
      status: status,
      createdAt: DateTime(2025),
    );

Task _task({
  String id = 't_1',
  String title = 'Build button component',
  TaskStatus status = TaskStatus.todo,
  TaskPriority priority = TaskPriority.medium,
}) =>
    Task(
      id: id,
      projectId: _projectId,
      title: title,
      description: 'A task description',
      status: status,
      priority: priority,
      dueDate: DateTime(2025, 12, 31),
      createdAt: DateTime(2025),
    );

/// Notifier that skips real loading and returns a fixed state.
class _FixedTasksNotifier extends ProjectTasksNotifier {
  _FixedTasksNotifier({
    required super.getTasksUseCase,
    required super.projectId,
    required ProjectTasksState fixedState,
  }) : _fixedState = fixedState;

  final ProjectTasksState _fixedState;

  @override
  ProjectTasksState get state => _fixedState;

  @override
  Future<void> loadTasks() async {}
}

/// Return type for build page helper functions.
typedef _PageInfo = ({Widget widget, _NoopProjectNotifier listNotifier});

/// Wraps [ProjectDetailsScreen] in a controlled [ProviderScope] under GoRouter.
_PageInfo _buildPage({
  required Project project,
  ProjectTasksState tasksState = const ProjectTasksState.loading(),
  bool isAdmin = false,
  MockDeleteProjectUseCase? mockDelete,
}) {
  final mockGetProject = MockGetProjectUseCase();
  final mockGetTasks = MockGetTasksUseCase();
  final listNotifier = _NoopProjectNotifier();

  when(() => mockGetProject(any())).thenAnswer((_) async => project);
  when(() => mockGetTasks(any())).thenAnswer((_) async => []);

  final router = GoRouter(
    initialLocation: '/projects/$_projectId',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: Text('Project List')),
      ),
      GoRoute(
        path: '/projects/:id',
        builder: (context, state) =>
            ProjectDetailsScreen(id: state.pathParameters['id']!),
      ),
    ],
  );

  final widget = ProviderScope(
    overrides: [
      getProjectUseCaseProvider.overrideWithValue(mockGetProject),
      getTasksUseCaseProvider.overrideWithValue(mockGetTasks),
      if (mockDelete != null)
        deleteProjectUseCaseProvider.overrideWithValue(mockDelete),
      authorizationServiceProvider.overrideWith(
        (ref) => isAdmin ? _AdminAuthService() : _NoopAuthService(),
      ),
      projectNotifierProvider('org_1').overrideWith((ref) => listNotifier),
      projectTasksNotifierProvider(_projectId).overrideWith(
        (ref) => _FixedTasksNotifier(
          getTasksUseCase: mockGetTasks,
          projectId: _projectId,
          fixedState: tasksState,
        ),
      ),
    ],
    child: MaterialApp.router(routerConfig: router),
  );

  return (widget: widget, listNotifier: listNotifier);
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  setUpAll(() {
    registerFallbackValue('');
    registerFallbackValue(_project());
  });

  // ── 24.02 — ProjectHeader ─────────────────────────────────────────────────

  group('24.02 — ProjectHeader widget', () {
    testWidgets('renders project name', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectHeader(
              project: _project(name: 'My Project'),
              isDark: false,
            ),
          ),
        ),
      );
      expect(find.text('My Project'), findsOneWidget);
    });

    testWidgets('renders description when non-empty', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectHeader(
              project: _project(description: 'A rich description'),
              isDark: false,
            ),
          ),
        ),
      );
      expect(find.text('A rich description'), findsOneWidget);
    });

    testWidgets('renders Active status pill', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectHeader(
              project: _project(status: ProjectStatus.active),
              isDark: false,
            ),
          ),
        ),
      );
      expect(find.text('Active'), findsOneWidget);
    });

    testWidgets('renders Completed status pill', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectHeader(
              project: _project(status: ProjectStatus.completed),
              isDark: false,
            ),
          ),
        ),
      );
      expect(find.text('Completed'), findsOneWidget);
    });
  });

  // ── 24.03 — TaskSummaryStrip ──────────────────────────────────────────────

  group('24.03 — TaskSummaryStrip widget', () {
    testWidgets('renders all four count labels', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TaskSummaryStrip(
              todo: 2,
              inProgress: 1,
              review: 3,
              done: 4,
              isDark: false,
            ),
          ),
        ),
      );
      expect(find.text('Todo'), findsOneWidget);
      expect(find.text('In Progress'), findsOneWidget);
      expect(find.text('Review'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
    });

    testWidgets('renders correct counts', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TaskSummaryStrip(
              todo: 5,
              inProgress: 2,
              review: 0,
              done: 8,
              isDark: false,
            ),
          ),
        ),
      );
      expect(find.text('5'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
    });
  });

  // ── 24.04 — ProjectTaskTile ───────────────────────────────────────────────

  group('24.04 — ProjectTaskTile widget', () {
    testWidgets('renders task title', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectTaskTile(
              task: _task(title: 'Write unit tests'),
              isDark: false,
            ),
          ),
        ),
      );
      expect(find.text('Write unit tests'), findsOneWidget);
    });

    testWidgets('renders priority badge for medium', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectTaskTile(
              task: _task(priority: TaskPriority.medium),
              isDark: false,
            ),
          ),
        ),
      );
      expect(find.text('Med'), findsOneWidget);
    });

    testWidgets('renders priority badge for urgent', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectTaskTile(
              task: _task(priority: TaskPriority.urgent),
              isDark: false,
            ),
          ),
        ),
      );
      expect(find.text('Urgent'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectTaskTile(
              task: _task(),
              isDark: false,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(ProjectTaskTile));
      expect(tapped, isTrue);
    });
  });

  // ── 24.05 — ProjectDetailsScreen states ──────────────────────────────────

  group('24.05 — ProjectDetailsScreen states', () {
    testWidgets('shows loading spinner while tasks are loading', (tester) async {
      await tester.pumpWidget(
        _buildPage(
          project: _project(),
          tasksState: const ProjectTasksState.loading(),
        ).widget,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('shows empty state when no tasks', (tester) async {
      await tester.pumpWidget(
        _buildPage(
          project: _project(),
          tasksState: const ProjectTasksState.empty(),
        ).widget,
      );
      await tester.pumpAndSettle();

      expect(find.text('No tasks yet'), findsOneWidget);
    });

    testWidgets('shows error state with message and retry button', (tester) async {
      await tester.pumpWidget(
        _buildPage(
          project: _project(),
          tasksState: const ProjectTasksState.error('Connection failed'),
        ).widget,
      );
      await tester.pumpAndSettle();

      expect(find.text('Failed to load tasks'), findsOneWidget);
      expect(find.text('Connection failed'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('renders task tiles in success state', (tester) async {
      final tasks = [
        _task(id: 't_1', title: 'Design tokens'),
        _task(id: 't_2', title: 'Button component'),
      ];
      await tester.pumpWidget(
        _buildPage(
          project: _project(),
          tasksState: ProjectTasksState.success(tasks),
        ).widget,
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProjectTaskTile), findsNWidgets(2));
      expect(find.text('Design tokens'), findsOneWidget);
      expect(find.text('Button component'), findsOneWidget);
    });

    testWidgets('renders ProjectHeader widget on success', (tester) async {
      await tester.pumpWidget(
        _buildPage(
          project: _project(name: 'Tokenizer'),
          tasksState: const ProjectTasksState.success([]),
        ).widget,
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProjectHeader), findsOneWidget);
    });

    testWidgets('renders TaskSummaryStrip widget on success', (tester) async {
      await tester.pumpWidget(
        _buildPage(
          project: _project(),
          tasksState: ProjectTasksState.success([
            _task(status: TaskStatus.todo),
            _task(id: 't_2', status: TaskStatus.done),
          ]),
        ).widget,
      );
      await tester.pumpAndSettle();

      expect(find.byType(TaskSummaryStrip), findsOneWidget);
    });
  });

  // ── PHASE 27 — PROJECT DELETE ─────────────────────────────────────────────

  group('PHASE 27 — Project Delete', () {
    testWidgets('non-admin user cannot see delete button', (tester) async {
      await tester.pumpWidget(
        _buildPage(
          project: _project(),
          tasksState: const ProjectTasksState.success([]),
          isAdmin: false,
        ).widget,
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
    });

    testWidgets('admin user can see delete button and clicking it shows confirmation dialog',
        (tester) async {
      await tester.pumpWidget(
        _buildPage(
          project: _project(),
          tasksState: const ProjectTasksState.success([]),
          isAdmin: true,
        ).widget,
      );
      await tester.pumpAndSettle();

      final deleteIconFinder = find.byIcon(Icons.delete_outline_rounded);
      expect(deleteIconFinder, findsOneWidget);

      await tester.tap(deleteIconFinder);
      await tester.pumpAndSettle();

      // Deletion confirmation dialog details
      expect(find.text('Delete project?'), findsOneWidget);
      expect(
        find.text('This will permanently delete the project and all its tasks.'),
        findsOneWidget,
      );
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('clicking Cancel in deletion confirmation closes dialog', (tester) async {
      await tester.pumpWidget(
        _buildPage(
          project: _project(),
          tasksState: const ProjectTasksState.success([]),
          isAdmin: true,
        ).widget,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Delete project?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Delete project?'), findsNothing);
    });

    testWidgets('successful deletion executes usecase, refreshes list, pops details, and shows snackbar',
        (tester) async {
      final mockDelete = MockDeleteProjectUseCase();
      when(() => mockDelete.call(_projectId)).thenAnswer((_) async {});

      final page = _buildPage(
        project: _project(name: 'Launch Plan'),
        tasksState: const ProjectTasksState.success([]),
        isAdmin: true,
        mockDelete: mockDelete,
      );

      await tester.pumpWidget(page.widget);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();

      // Tap Delete in dialog
      await tester.tap(find.text('Delete'));
      // Wait for async task to complete
      await tester.pump();
      await tester.pumpAndSettle();

      // Verify DeleteProjectUseCase invoked
      verify(() => mockDelete.call(_projectId)).called(1);

      // Verify list refresh notifier invoked
      expect(page.listNotifier.refreshCount, 1);

      // Verify details page popped (now showing the fallback router project list)
      expect(find.text('Project List'), findsOneWidget);
      expect(find.byType(ProjectDetailsScreen), findsNothing);

      // Verify success snackbar shown
      expect(find.text('Project "Launch Plan" deleted'), findsOneWidget);
    });

    testWidgets('failed deletion displays error snackbar and keeps details screen open',
        (tester) async {
      final mockDelete = MockDeleteProjectUseCase();
      when(() => mockDelete.call(_projectId)).thenThrow(
        Exception('Deletion error from database.'),
      );

      final page = _buildPage(
        project: _project(name: 'Launch Plan'),
        tasksState: const ProjectTasksState.success([]),
        isAdmin: true,
        mockDelete: mockDelete,
      );

      await tester.pumpWidget(page.widget);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();

      // Tap Delete in dialog
      await tester.tap(find.text('Delete'));
      // Wait for error propagation
      await tester.pump();
      await tester.pumpAndSettle();

      // Verify DeleteProjectUseCase invoked
      verify(() => mockDelete.call(_projectId)).called(1);

      // Verify list notifier was not refreshed (due to failure)
      expect(page.listNotifier.refreshCount, 0);

      // Details page should still be visible
      expect(find.byType(ProjectDetailsScreen), findsOneWidget);

      // Error message mapped by ErrorMapper should be visible in snackbar
      expect(find.text('Deletion error from database.'), findsOneWidget);
    });
  });
}
