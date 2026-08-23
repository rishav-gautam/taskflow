import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/tasks/presentation/task_list_page.dart';
import 'package:taskflow/features/tasks/presentation/widgets/task_card.dart';

class MockGetProjectUseCase extends Mock implements GetProjectUseCase {}
class MockGetTasksUseCase extends Mock implements GetTasksUseCase {}
class MockCreateTaskUseCase extends Mock implements CreateTaskUseCase {}
class MockUpdateTaskUseCase extends Mock implements UpdateTaskUseCase {}
class MockDeleteTaskUseCase extends Mock implements DeleteTaskUseCase {}
class MockAssignTaskUseCase extends Mock implements AssignTaskUseCase {}
class MockUnassignTaskUseCase extends Mock implements UnassignTaskUseCase {}
class MockGetOrganizationMembersUseCase extends Mock implements GetOrganizationMembersUseCase {}

const _projectId = 'p_1';
const _orgId = 'org_1';

Project _project() => Project(
      id: _projectId,
      orgId: _orgId,
      name: 'Design System',
      description: 'Design system migration',
      taskCount: 2,
      status: ProjectStatus.active,
      createdAt: DateTime(2025),
    );

Task _task({
  String id = 't_1',
  String title = 'Design Tokens',
  TaskStatus status = TaskStatus.todo,
  TaskPriority priority = TaskPriority.medium,
  String? assigneeId,
}) =>
    Task(
      id: id,
      projectId: _projectId,
      title: title,
      description: 'Task description',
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

  setUp(() {
    mockGetProject = MockGetProjectUseCase();
    mockGetTasks = MockGetTasksUseCase();
    mockCreateTask = MockCreateTaskUseCase();
    mockUpdateTask = MockUpdateTaskUseCase();
    mockDeleteTask = MockDeleteTaskUseCase();
    mockAssignTask = MockAssignTaskUseCase();
    mockUnassignTask = MockUnassignTaskUseCase();
    mockGetMembers = MockGetOrganizationMembersUseCase();

    when(() => mockGetProject(_projectId)).thenAnswer((_) async => _project());
    when(() => mockGetTasks(_projectId)).thenAnswer((_) async => []);
    when(() => mockGetMembers(_orgId)).thenAnswer((_) async => [_user()]);
  });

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

  Widget buildTaskList(ProviderContainer container) {
    return UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        home: TaskListPage(projectId: _projectId),
      ),
    );
  }

  group('51.01 — Task Loading State', () {
    testWidgets('shows loading progress indicator while loading', (tester) async {
      when(() => mockGetProject(_projectId)).thenAnswer(
        (_) => Future.delayed(const Duration(seconds: 1), _project),
      );

      final container = makeContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(buildTaskList(container));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();
    });
  });

  group('51.02 — Task Empty State', () {
    testWidgets('shows empty view when no tasks exist', (tester) async {
      when(() => mockGetTasks(_projectId)).thenAnswer((_) async => []);

      final container = makeContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(buildTaskList(container));
      await tester.pumpAndSettle();

      expect(find.text('No tasks yet'), findsOneWidget);
    });
  });

  group('51.03 — Task Error State', () {
    testWidgets('shows error view when fetching tasks fails', (tester) async {
      when(() => mockGetTasks(_projectId)).thenThrow(
        const UnknownAppException(message: 'Failed to load tasks'),
      );

      final container = makeContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(buildTaskList(container));
      await tester.pumpAndSettle();

      expect(find.text('Failed to load tasks'), findsWidgets);
    });
  });

  group('51.04 — Task Success State', () {
    testWidgets('renders task card list with task titles and dates', (tester) async {
      when(() => mockGetTasks(_projectId)).thenAnswer(
        (_) async => [
          _task(id: 't_1', title: 'Task Alpha'),
          _task(id: 't_2', title: 'Task Beta'),
        ],
      );

      final container = makeContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(buildTaskList(container));
      await tester.pumpAndSettle();

      expect(find.text('Task Alpha'), findsOneWidget);
      expect(find.text('Task Beta'), findsOneWidget);
    });
  });

  group('51.05 & 51.06 — Task Status and Priority Badges', () {
    testWidgets('renders status and priority badges accurately', (tester) async {
      final task = _task(
        title: 'Badge Testing Task',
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
      await tester.pumpAndSettle();

      expect(find.text('INPROGRESS'), findsOneWidget);
      expect(find.text('URGENT'), findsOneWidget);
    });
  });

  group('51.07 — Task Assignee Display', () {
    testWidgets('renders assignee name when assigned', (tester) async {
      final task = _task(
        title: 'Assignee Task',
        assigneeId: 'u_1',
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
      await tester.pumpAndSettle();

      expect(find.text('Jane Doe'), findsOneWidget);
    });

    testWidgets('renders Unassigned when no assignee is present', (tester) async {
      final task = _task(assigneeId: null);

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
      await tester.pumpAndSettle();

      expect(find.text('Unassigned'), findsOneWidget);
    });
  });
}
