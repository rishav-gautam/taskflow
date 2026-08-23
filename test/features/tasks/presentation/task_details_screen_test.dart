import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/repositories/repositories.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/task/presentation/task_details_screen.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockGetProjectUseCase extends Mock implements GetProjectUseCase {}
class MockGetTaskUseCase extends Mock implements GetTaskUseCase {}
class MockGetTasksUseCase extends Mock implements GetTasksUseCase {}
class MockUpdateTaskUseCase extends Mock implements UpdateTaskUseCase {}
class MockAssignTaskUseCase extends Mock implements AssignTaskUseCase {}
class MockUnassignTaskUseCase extends Mock implements UnassignTaskUseCase {}
class MockGetOrganizationMembersUseCase extends Mock
    implements GetOrganizationMembersUseCase {}
class MockTaskRepository extends Mock implements TaskRepository {}
class MockDeleteTaskUseCase extends Mock implements DeleteTaskUseCase {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

const _projectId = 'p_1';
const _taskId = 't_1';
const _orgId = 'org_1';

Project _project() => Project(
      id: _projectId,
      orgId: _orgId,
      name: 'Alpha Project',
      description: 'Project details description',
      taskCount: 1,
      status: ProjectStatus.active,
      createdAt: DateTime(2025),
    );

Task _task({
  String? assigneeId = 'u_1',
  TaskStatus status = TaskStatus.todo,
  TaskPriority priority = TaskPriority.high,
}) => Task(
      id: _taskId,
      projectId: _projectId,
      title: 'Design Logo',
      description: 'Build a premium vector logo asset.',
      status: status,
      priority: priority,
      assigneeId: assigneeId,
      dueDate: DateTime(2026, 12, 31),
      createdAt: DateTime(2025),
    );

User _user() => const User(
      id: 'u_1',
      name: 'Jane Doe',
      email: 'jane@test.com',
      avatarUrl: '',
    );

Comment _comment() => Comment(
      id: 'c_1',
      taskId: _taskId,
      authorId: 'u_1',
      body: 'I have started draft sketch.',
      createdAt: DateTime(2026, 1, 1, 10, 30),
    );

void main() {
  late MockGetProjectUseCase mockGetProject;
  late MockGetTaskUseCase mockGetTask;
  late MockGetTasksUseCase mockGetTasks;
  late MockUpdateTaskUseCase mockUpdateTask;
  late MockAssignTaskUseCase mockAssignTask;
  late MockUnassignTaskUseCase mockUnassignTask;
  late MockGetOrganizationMembersUseCase mockGetMembers;
  late MockTaskRepository mockTaskRepository;
  late MockDeleteTaskUseCase mockDeleteTask;

  setUpAll(() {
    registerFallbackValue(_task());
    registerFallbackValue('');
  });

  setUp(() {
    mockGetProject = MockGetProjectUseCase();
    mockGetTask = MockGetTaskUseCase();
    mockGetTasks = MockGetTasksUseCase();
    mockUpdateTask = MockUpdateTaskUseCase();
    mockAssignTask = MockAssignTaskUseCase();
    mockUnassignTask = MockUnassignTaskUseCase();
    mockGetMembers = MockGetOrganizationMembersUseCase();
    mockTaskRepository = MockTaskRepository();
    mockDeleteTask = MockDeleteTaskUseCase();

    // Default setups
    when(() => mockGetProject(_projectId)).thenAnswer((_) async => _project());
    when(() => mockGetTask(_taskId)).thenAnswer((_) async => _task());
    when(() => mockGetTasks(_projectId)).thenAnswer((_) async => [_task()]);
    when(() => mockGetMembers(_orgId)).thenAnswer((_) async => [_user()]);
    when(() => mockTaskRepository.getCommentsForTask(_taskId))
        .thenAnswer((_) async => [_comment()]);
  });

  group('32.10 — TaskDetailsScreen Integration Widget Tests', () {
    ProviderContainer makeContainer() {
      return ProviderContainer(
        overrides: [
          getProjectUseCaseProvider.overrideWithValue(mockGetProject),
          getTaskUseCaseProvider.overrideWithValue(mockGetTask),
          getTasksUseCaseProvider.overrideWithValue(mockGetTasks),
          updateTaskUseCaseProvider.overrideWithValue(mockUpdateTask),
          assignTaskUseCaseProvider.overrideWithValue(mockAssignTask),
          unassignTaskUseCaseProvider.overrideWithValue(mockUnassignTask),
          getOrganizationMembersUseCaseProvider.overrideWithValue(mockGetMembers),
          taskRepositoryProvider.overrideWithValue(mockTaskRepository),
          deleteTaskUseCaseProvider.overrideWithValue(mockDeleteTask),
        ],
      );
    }

    Widget buildPage(ProviderContainer container) {
      return UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/projects/$_projectId/tasks/$_taskId',
            routes: [
              GoRoute(
                path: '/projects/:id/tasks/:taskId',
                builder: (context, state) => const TaskDetailsScreen(
                  projectId: _projectId,
                  taskId: _taskId,
                ),
              ),
            ],
          ),
        ),
      );
    }

    testWidgets('32.02, 32.03, 32.08 — displays task title, project name, details, and comments list', (tester) async {
      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Verify Project and Task information
      expect(find.text('ALPHA PROJECT'), findsOneWidget);
      expect(find.text('Design Logo'), findsOneWidget);
      expect(find.text('Build a premium vector logo asset.'), findsOneWidget);

      // Verify dropdowns default values
      expect(find.text('To Do'), findsOneWidget);
      expect(find.text('High'), findsOneWidget);
      expect(find.text('2026-12-31'), findsOneWidget);

      // Verify Comments render
      expect(find.text('Jane Doe'), findsWidgets); // Jane Doe is both assignee and comment author
      expect(find.text('I have started draft sketch.'), findsOneWidget);
    });

    testWidgets('32.04 — Status Selector Dropdown updates status correctly', (tester) async {
      when(() => mockUpdateTask(any())).thenAnswer((_) async => _task(status: TaskStatus.inProgress));

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Tap on status dropdown
      await tester.tap(find.byKey(const Key('status_dropdown')));
      await tester.pumpAndSettle();

      // Select In Progress
      await tester.tap(find.text('In Progress').last);
      await tester.pumpAndSettle();

      // Verify usecase was called
      verify(() => mockUpdateTask(any(that: isA<Task>().having((t) => t.status, 'status', TaskStatus.inProgress)))).called(1);
    });

    testWidgets('32.05 — Priority Selector Dropdown updates priority correctly', (tester) async {
      when(() => mockUpdateTask(any())).thenAnswer((_) async => _task(priority: TaskPriority.urgent));

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Tap priority dropdown
      await tester.tap(find.byKey(const Key('priority_dropdown')));
      await tester.pumpAndSettle();

      // Select Urgent
      await tester.tap(find.text('Urgent').last);
      await tester.pumpAndSettle();

      // Verify usecase
      verify(() => mockUpdateTask(any(that: isA<Task>().having((t) => t.priority, 'priority', TaskPriority.urgent)))).called(1);
    });

    testWidgets('32.07 — Assignee Dropdown unassigns user correctly', (tester) async {
      when(() => mockUnassignTask(_taskId)).thenAnswer((_) async => _task(assigneeId: null));

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Tap Assignee dropdown
      await tester.tap(find.byKey(const Key('assignee_dropdown')));
      await tester.pumpAndSettle();

      // Select Unassigned
      await tester.tap(find.text('Unassigned').last);
      await tester.pumpAndSettle();

      // Verify usecase call
      verify(() => mockUnassignTask(_taskId)).called(1);
    });

    testWidgets('32.09 — renders error screen correctly if task is not found', (tester) async {
      when(() => mockGetTask(_taskId)).thenThrow(Exception('Task not found in mock db'));

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Should display Task Not Found screen
      expect(find.text('Task Not Found'), findsOneWidget);
      expect(find.text('Back to Tasks'), findsOneWidget);
    });

    testWidgets('35.06 — Delete Task Flow cancels correctly', (tester) async {
      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Tap Delete icon in AppBar
      expect(find.byKey(const Key('delete_task_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('delete_task_button')));
      await tester.pumpAndSettle();

      // Verify dialog renders
      expect(find.text('Delete Task'), findsWidgets); // Dialog title
      expect(find.text('Cancel'), findsOneWidget);

      // Tap Cancel
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Verify dialog dismissed and deleteTask not called
      expect(find.text('Delete Task'), findsNothing);
      verifyNever(() => mockDeleteTask(any()));
    });

    testWidgets('35.06 — Delete Task Flow confirms and deletes successfully', (tester) async {
      when(() => mockDeleteTask(_taskId)).thenAnswer((_) async {});

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Tap Delete icon in AppBar
      await tester.tap(find.byKey(const Key('delete_task_button')));
      await tester.pumpAndSettle();

      // Tap Delete inside confirmation dialog
      expect(find.byKey(const Key('confirm_delete_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('confirm_delete_button')));
      await tester.pump(); // Use pump to avoid CircularProgressIndicator animation timeouts

      // Verify mockDeleteTask was called with expected task id
      verify(() => mockDeleteTask(_taskId)).called(1);
    });
  });
}
