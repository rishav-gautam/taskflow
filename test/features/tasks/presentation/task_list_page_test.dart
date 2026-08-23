import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/tasks/presentation/task_list_page.dart';
import 'package:taskflow/features/tasks/presentation/widgets/task_card.dart';
import 'package:taskflow/features/tasks/state/task_notifier.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockGetProjectUseCase extends Mock implements GetProjectUseCase {}
class MockGetTasksUseCase extends Mock implements GetTasksUseCase {}
class MockCreateTaskUseCase extends Mock implements CreateTaskUseCase {}
class MockUpdateTaskUseCase extends Mock implements UpdateTaskUseCase {}
class MockDeleteTaskUseCase extends Mock implements DeleteTaskUseCase {}
class MockAssignTaskUseCase extends Mock implements AssignTaskUseCase {}
class MockUnassignTaskUseCase extends Mock implements UnassignTaskUseCase {}
class MockGetOrganizationMembersUseCase extends Mock implements GetOrganizationMembersUseCase {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

const _projectId = 'p_1';
const _orgId = 'org_1';

Project _project() => Project(
      id: _projectId,
      orgId: _orgId,
      name: 'tokenizer',
      description: 'tokenizer design',
      taskCount: 2,
      status: ProjectStatus.active,
      createdAt: DateTime(2025),
    );

Task _task({
  String id = 't_1',
  String title = 'Design icons',
  TaskStatus status = TaskStatus.todo,
  TaskPriority priority = TaskPriority.medium,
  String? assigneeId,
}) =>
    Task(
      id: id,
      projectId: _projectId,
      title: title,
      description: 'desc',
      status: status,
      priority: priority,
      assigneeId: assigneeId,
      dueDate: DateTime(2025, 12, 31),
      createdAt: DateTime(2025),
    );

User _user({String id = 'u_1', String name = 'Jane Doe'}) => User(
      id: id,
      name: name,
      email: '$id@test.com',
      avatarUrl: '',
    );

void main() {
  late MockGetProjectUseCase mockGetProject;
  late MockGetTasksUseCase mockGetTasks;
  late MockCreateTaskUseCase mockCreateTask;
  late MockUpdateTaskUseCase mockUpdateTask;
  late MockDeleteTaskUseCase mockDeleteTask;
  late MockAssignTaskUseCase mockAssignTask;
  late MockUnassignTaskUseCase mockUnassignTask;
  late MockGetOrganizationMembersUseCase mockGetMembers;

  setUpAll(() {
    registerFallbackValue(_task());
    registerFallbackValue('');
  });

  setUp(() {
    mockGetProject = MockGetProjectUseCase();
    mockGetTasks = MockGetTasksUseCase();
    mockCreateTask = MockCreateTaskUseCase();
    mockUpdateTask = MockUpdateTaskUseCase();
    mockDeleteTask = MockDeleteTaskUseCase();
    mockAssignTask = MockAssignTaskUseCase();
    mockUnassignTask = MockUnassignTaskUseCase();
    mockGetMembers = MockGetOrganizationMembersUseCase();

    // Default mock stubs to prevent unhandled invocations returning Null
    when(() => mockGetTasks(any())).thenAnswer((_) async => []);
    when(() => mockGetMembers(any())).thenAnswer((_) async => []);
  });

  // -------------------------------------------------------------------------
  // 30.01 — TaskCard Widget Tests
  // -------------------------------------------------------------------------

  group('30.01 — TaskCard widget', () {
    testWidgets('renders all fields and badges correctly', (tester) async {
      final task = _task(
        title: 'Implement notifier',
        status: TaskStatus.inProgress,
        priority: TaskPriority.urgent,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskCard(
              task: task,
              assigneeName: 'Jane Doe',
            ),
          ),
        ),
      );

      expect(find.text('Implement notifier'), findsOneWidget);
      expect(find.text('INPROGRESS'), findsOneWidget);
      expect(find.text('URGENT'), findsOneWidget);
      expect(find.text('Jane Doe'), findsOneWidget);
      expect(find.text('Dec 31, 2025'), findsOneWidget);
    });

    testWidgets('renders Unassigned when assignee name is null', (tester) async {
      final task = _task();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskCard(
              task: task,
              assigneeName: null,
            ),
          ),
        ),
      );

      expect(find.text('Unassigned'), findsOneWidget);
    });

    testWidgets('triggers onTap callback when clicked', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskCard(
              task: _task(),
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TaskCard));
      expect(tapped, isTrue);
    });
  });

  // -------------------------------------------------------------------------
  // 30.02 — TaskListPage Integration/Widget Tests
  // -------------------------------------------------------------------------

  group('30.02 — TaskListPage tests', () {
    ProviderContainer makeContainer() {
      return ProviderContainer(
        overrides: [
          getProjectUseCaseProvider.overrideWithValue(mockGetProject),
          getTasksUseCaseProvider.overrideWithValue(mockGetTasks),
          createTaskUseCaseProvider.overrideWithValue(mockCreateTask),
          updateTaskUseCaseProvider.overrideWithValue(mockUpdateTask),
          deleteTaskUseCaseProvider.overrideWithValue(mockDeleteTask),
          assignTaskUseCaseProvider.overrideWithValue(mockAssignTask),
          unassignTaskUseCaseProvider.overrideWithValue(mockUnassignTask),
          getOrganizationMembersUseCaseProvider.overrideWithValue(mockGetMembers),
        ],
      );
    }

    Widget buildPage(ProviderContainer container, {Project? initial}) {
      return UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/projects/$_projectId/tasks',
            routes: [
              GoRoute(
                path: '/projects/:id/tasks',
                builder: (context, state) => TaskListPage(
                  projectId: _projectId,
                  initialProject: initial,
                ),
              ),
              GoRoute(
                path: '/projects/:id/tasks/:taskId',
                builder: (context, state) => const Scaffold(body: Text('Task Detail Screen')),
              ),
            ],
          ),
        ),
      );
    }

    testWidgets('30.03 — shows loading state while loading project', (tester) async {
      when(() => mockGetProject(_projectId)).thenAnswer(
        (_) => Future.delayed(const Duration(milliseconds: 100), () => _project()),
      );

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();
    });

    testWidgets('30.05 — shows error when project loading fails', (tester) async {
      when(() => mockGetProject(_projectId)).thenThrow(Exception('Project not found'));

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      expect(find.text('Project not found'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('30.04 — shows empty state when task notifier is empty', (tester) async {
      when(() => mockGetProject(_projectId)).thenAnswer((_) async => _project());
      when(() => mockGetMembers(_orgId)).thenAnswer((_) async => []);
      when(() => mockGetTasks(_projectId)).thenAnswer((_) async => []);

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      expect(find.text('No tasks yet'), findsOneWidget);
    });

    testWidgets('renders list of tasks on success', (tester) async {
      final project = _project();
      final member = _user(id: 'u_1', name: 'Alice');
      final task1 = _task(id: 't_1', title: 'Task one', assigneeId: 'u_1');
      final task2 = _task(id: 't_2', title: 'Task two', assigneeId: null);

      when(() => mockGetProject(_projectId)).thenAnswer((_) async => project);
      when(() => mockGetMembers(_orgId)).thenAnswer((_) async => [member]);
      when(() => mockGetTasks(_projectId)).thenAnswer((_) async => [task1, task2]);

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      expect(find.text('tokenizer Tasks'), findsOneWidget);
      expect(find.byType(TaskCard), findsNWidgets(2));
      expect(find.text('Task one'), findsOneWidget);
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Task two'), findsOneWidget);
    });

    testWidgets('filters - shows search empty state and clear button when filters result in empty list', (tester) async {
      final project = _project();
      final task = _task(id: 't_1', title: 'Task one', status: TaskStatus.todo);

      when(() => mockGetProject(_projectId)).thenAnswer((_) async => project);
      when(() => mockGetMembers(_orgId)).thenAnswer((_) async => []);
      when(() => mockGetTasks(_projectId)).thenAnswer((_) async => [task]);

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      expect(find.text('Task one'), findsOneWidget);

      // Apply filter that doesn't match
      container
          .read(taskNotifierProvider(_projectId).notifier)
          .setFilter(const TaskFilter(status: TaskStatus.inProgress));
      await tester.pumpAndSettle();

      expect(find.text('No tasks match your filters'), findsOneWidget);
      expect(find.text('Clear Filters'), findsOneWidget);

      // Clear filter
      await tester.tap(find.text('Clear Filters'));
      await tester.pumpAndSettle();

      expect(find.text('Task one'), findsOneWidget);
    });

    testWidgets('tapping a task navigates to task detail page', (tester) async {
      final project = _project();
      final task = _task(id: 't_99', title: 'Interactive task');

      when(() => mockGetProject(_projectId)).thenAnswer((_) async => project);
      when(() => mockGetMembers(_orgId)).thenAnswer((_) async => []);
      when(() => mockGetTasks(_projectId)).thenAnswer((_) async => [task]);

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Interactive task'));
      await tester.pumpAndSettle();

      expect(find.text('Task Detail Screen'), findsOneWidget);
    });
  });
}
