import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/tasks/presentation/task_create_page.dart';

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
    when(() => mockGetMembers(_orgId)).thenAnswer((_) async => [_user()]);
    when(() => mockGetTasks(_projectId)).thenAnswer((_) async => []);
  });

  group('33.11 — TaskCreatePage Widget Integration Tests', () {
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
            initialLocation: '/projects/$_projectId/tasks/new',
            routes: [
              GoRoute(
                path: '/projects/:id/tasks/new',
                builder: (context, state) => const TaskCreatePage(
                  projectId: _projectId,
                ),
              ),
            ],
          ),
        ),
      );
    }

    testWidgets('displays all form fields with default values', (tester) async {
      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      expect(find.text('Create Task'), findsWidgets); // Header & button might match
      expect(find.byKey(const Key('title_field')), findsOneWidget);
      expect(find.byKey(const Key('description_field')), findsOneWidget);
      expect(find.byKey(const Key('status_dropdown')), findsOneWidget);
      expect(find.byKey(const Key('priority_dropdown')), findsOneWidget);
      expect(find.byKey(const Key('assignee_dropdown')), findsOneWidget);
      expect(find.byKey(const Key('due_date_button')), findsOneWidget);
      expect(find.byKey(const Key('submit_button')), findsOneWidget);

      // Default values
      expect(find.text('To Do'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('Unassigned'), findsOneWidget);
    });

    testWidgets('shows validation warning when submitting empty title', (tester) async {
      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Submit form without entering a title
      final submitButton = find.byKey(const Key('submit_button'));
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Verify validator feedback
      expect(find.text('Title is required'), findsOneWidget);
      verifyNever(() => mockCreateTask(any()));
    });

    testWidgets('submits request and dispatches task to usecase with correct inputs', (tester) async {
      final now = DateTime.now();
      when(() => mockCreateTask(any())).thenAnswer(
        (_) async => Task(
          id: 't_generated',
          projectId: _projectId,
          title: 'Implement Auth API',
          description: 'Build backend routes.',
          status: TaskStatus.inProgress,
          priority: TaskPriority.high,
          dueDate: now,
          assigneeId: 'u_1',
          createdAt: now,
        ),
      );

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Enter Title
      await tester.enterText(find.byKey(const Key('title_field')), 'Implement Auth API');
      // Enter Description
      await tester.enterText(find.byKey(const Key('description_field')), 'Build backend routes.');

      // Change Status
      final statusDropdown = find.byKey(const Key('status_dropdown'));
      await tester.ensureVisible(statusDropdown);
      await tester.tap(statusDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('In Progress').last);
      await tester.pumpAndSettle();

      // Change Priority
      final priorityDropdown = find.byKey(const Key('priority_dropdown'));
      await tester.ensureVisible(priorityDropdown);
      await tester.tap(priorityDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('High').last);
      await tester.pumpAndSettle();

      // Change Assignee
      final assigneeDropdown = find.byKey(const Key('assignee_dropdown'));
      await tester.ensureVisible(assigneeDropdown);
      await tester.tap(assigneeDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jane Doe').last);
      await tester.pumpAndSettle();

      // Submit Task
      final submitButton = find.byKey(const Key('submit_button'));
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pump(); // Use pump instead of pumpAndSettle to avoid infinite progress indicator animation timeout

      // Verify mockCreateTask was invoked with inputs matching expected values
      verify(
        () => mockCreateTask(
          any(
            that: isA<Task>()
                .having((t) => t.title, 'title', 'Implement Auth API')
                .having((t) => t.description, 'description', 'Build backend routes.')
                .having((t) => t.status, 'status', TaskStatus.inProgress)
                .having((t) => t.priority, 'priority', TaskPriority.high)
                .having((t) => t.assigneeId, 'assigneeId', 'u_1'),
          ),
        ),
      ).called(1);
    });
  });
}
