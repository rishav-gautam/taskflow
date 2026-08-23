import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/tasks/presentation/task_edit_page.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockGetProjectUseCase extends Mock implements GetProjectUseCase {}
class MockGetTaskUseCase extends Mock implements GetTaskUseCase {}
class MockGetTasksUseCase extends Mock implements GetTasksUseCase {}
class MockCreateTaskUseCase extends Mock implements CreateTaskUseCase {}
class MockUpdateTaskUseCase extends Mock implements UpdateTaskUseCase {}
class MockAssignTaskUseCase extends Mock implements AssignTaskUseCase {}
class MockUnassignTaskUseCase extends Mock implements UnassignTaskUseCase {}
class MockGetOrganizationMembersUseCase extends Mock
    implements GetOrganizationMembersUseCase {}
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

Task _task() => Task(
      id: _taskId,
      projectId: _projectId,
      title: 'Original Title',
      description: 'Original Description',
      status: TaskStatus.todo,
      priority: TaskPriority.medium,
      dueDate: DateTime(2026, 8, 30),
      assigneeId: null,
      createdAt: DateTime(2025),
    );

User _user() => const User(
      id: 'u_1',
      name: 'Jane Doe',
      email: 'jane@test.com',
      avatarUrl: '',
    );

void main() {
  late MockGetProjectUseCase mockGetProject;
  late MockGetTaskUseCase mockGetTask;
  late MockGetTasksUseCase mockGetTasks;
  late MockCreateTaskUseCase mockCreateTask;
  late MockUpdateTaskUseCase mockUpdateTask;
  late MockAssignTaskUseCase mockAssignTask;
  late MockUnassignTaskUseCase mockUnassignTask;
  late MockGetOrganizationMembersUseCase mockGetMembers;
  late MockDeleteTaskUseCase mockDeleteTask;

  setUpAll(() {
    registerFallbackValue(
      Task(
        id: '',
        projectId: '',
        title: '',
        description: '',
        status: TaskStatus.todo,
        priority: TaskPriority.medium,
        dueDate: DateTime.now(),
        createdAt: DateTime.now(),
      ),
    );
  });

  setUp(() {
    mockGetProject = MockGetProjectUseCase();
    mockGetTask = MockGetTaskUseCase();
    mockGetTasks = MockGetTasksUseCase();
    mockCreateTask = MockCreateTaskUseCase();
    mockUpdateTask = MockUpdateTaskUseCase();
    mockAssignTask = MockAssignTaskUseCase();
    mockUnassignTask = MockUnassignTaskUseCase();
    mockGetMembers = MockGetOrganizationMembersUseCase();
    mockDeleteTask = MockDeleteTaskUseCase();

    // Default setups
    when(() => mockGetProject(_projectId)).thenAnswer((_) async => _project());
    when(() => mockGetTask(_taskId)).thenAnswer((_) async => _task());
    when(() => mockGetMembers(_orgId)).thenAnswer((_) async => [_user()]);
    when(() => mockGetTasks(_projectId)).thenAnswer((_) async => [_task()]);
  });

  group('34.11 — TaskEditPage Widget Integration Tests', () {
    ProviderContainer makeContainer() {
      return ProviderContainer(
        overrides: [
          getProjectUseCaseProvider.overrideWithValue(mockGetProject),
          getTaskUseCaseProvider.overrideWithValue(mockGetTask),
          getTasksUseCaseProvider.overrideWithValue(mockGetTasks),
          createTaskUseCaseProvider.overrideWithValue(mockCreateTask),
          updateTaskUseCaseProvider.overrideWithValue(mockUpdateTask),
          assignTaskUseCaseProvider.overrideWithValue(mockAssignTask),
          unassignTaskUseCaseProvider.overrideWithValue(mockUnassignTask),
          getOrganizationMembersUseCaseProvider.overrideWithValue(mockGetMembers),
          deleteTaskUseCaseProvider.overrideWithValue(mockDeleteTask),
        ],
      );
    }

    Widget buildPage(ProviderContainer container) {
      return UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/projects/$_projectId/tasks/$_taskId/edit',
            routes: [
              GoRoute(
                path: '/projects/:id/tasks/:taskId/edit',
                builder: (context, state) => const TaskEditPage(
                  projectId: _projectId,
                  taskId: _taskId,
                ),
              ),
            ],
          ),
        ),
      );
    }

    testWidgets('pre-fills all form fields with existing task data', (tester) async {
      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      expect(find.text('Edit Task'), findsWidgets);
      expect(find.byKey(const Key('title_field')), findsOneWidget);
      expect(find.byKey(const Key('description_field')), findsOneWidget);

      // Verify text values pre-populated
      expect(find.text('Original Title'), findsOneWidget);
      expect(find.text('Original Description'), findsOneWidget);
      expect(find.text('To Do'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('Unassigned'), findsOneWidget);
    });

    testWidgets('shows validation warning when title is set to empty', (tester) async {
      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Clear title input
      await tester.enterText(find.byKey(const Key('title_field')), '');
      
      // Submit form
      final submitButton = find.byKey(const Key('submit_button'));
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Verify validation warning
      expect(find.text('Title is required'), findsOneWidget);
      verifyNever(() => mockUpdateTask(any()));
    });

    testWidgets('saves and updates task through usecase with edited inputs', (tester) async {
      when(() => mockUpdateTask(any())).thenAnswer((_) async => _task());

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Update text fields
      await tester.enterText(find.byKey(const Key('title_field')), 'Updated Title');
      await tester.enterText(find.byKey(const Key('description_field')), 'Updated Description');

      // Change Status to In Progress
      final statusDropdown = find.byKey(const Key('status_dropdown'));
      await tester.ensureVisible(statusDropdown);
      await tester.tap(statusDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('In Progress').last);
      await tester.pumpAndSettle();

      // Change Priority to High
      final priorityDropdown = find.byKey(const Key('priority_dropdown'));
      await tester.ensureVisible(priorityDropdown);
      await tester.tap(priorityDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('High').last);
      await tester.pumpAndSettle();

      // Change Assignee to Jane Doe
      final assigneeDropdown = find.byKey(const Key('assignee_dropdown'));
      await tester.ensureVisible(assigneeDropdown);
      await tester.tap(assigneeDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jane Doe').last);
      await tester.pumpAndSettle();

      // Save changes
      final submitButton = find.byKey(const Key('submit_button'));
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pump(); // Use pump instead of pumpAndSettle to avoid infinite spinner overlay timeout

      // Verify mockUpdateTask was called with updated attributes
      verify(
        () => mockUpdateTask(
          any(
            that: isA<Task>()
                .having((t) => t.id, 'id', _taskId)
                .having((t) => t.title, 'title', 'Updated Title')
                .having((t) => t.description, 'description', 'Updated Description')
                .having((t) => t.status, 'status', TaskStatus.inProgress)
                .having((t) => t.priority, 'priority', TaskPriority.high)
                .having((t) => t.assigneeId, 'assigneeId', 'u_1'),
          ),
        ),
      ).called(1);
    });
  });
}
