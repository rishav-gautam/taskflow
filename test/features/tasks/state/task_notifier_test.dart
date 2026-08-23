import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/tasks/state/task_list_state.dart';
import 'package:taskflow/features/tasks/state/task_notifier.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockGetTasksUseCase extends Mock implements GetTasksUseCase {}
class MockCreateTaskUseCase extends Mock implements CreateTaskUseCase {}
class MockUpdateTaskUseCase extends Mock implements UpdateTaskUseCase {}
class MockDeleteTaskUseCase extends Mock implements DeleteTaskUseCase {}
class MockAssignTaskUseCase extends Mock implements AssignTaskUseCase {}
class MockUnassignTaskUseCase extends Mock implements UnassignTaskUseCase {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

const _projectId = 'p_1';

Task _task({
  String id = 't_1',
  String title = 'Setup notifier',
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

TaskNotifier _makeNotifier({
  required MockGetTasksUseCase get,
  required MockCreateTaskUseCase create,
  required MockUpdateTaskUseCase update,
  required MockDeleteTaskUseCase delete,
  required MockAssignTaskUseCase assign,
  required MockUnassignTaskUseCase unassign,
}) {
  return TaskNotifier(
    getTasksUseCase: get,
    createTaskUseCase: create,
    updateTaskUseCase: update,
    deleteTaskUseCase: delete,
    assignTaskUseCase: assign,
    unassignTaskUseCase: unassign,
    projectId: _projectId,
  );
}

void main() {
  late MockGetTasksUseCase mockGet;
  late MockCreateTaskUseCase mockCreate;
  late MockUpdateTaskUseCase mockUpdate;
  late MockDeleteTaskUseCase mockDelete;
  late MockAssignTaskUseCase mockAssign;
  late MockUnassignTaskUseCase mockUnassign;

  setUpAll(() {
    registerFallbackValue(_task());
    registerFallbackValue('');
    registerFallbackValue(TaskStatus.todo);
    registerFallbackValue(TaskPriority.medium);
  });

  setUp(() {
    mockGet = MockGetTasksUseCase();
    mockCreate = MockCreateTaskUseCase();
    mockUpdate = MockUpdateTaskUseCase();
    mockDelete = MockDeleteTaskUseCase();
    mockAssign = MockAssignTaskUseCase();
    mockUnassign = MockUnassignTaskUseCase();
  });

  group('29.02 — TaskNotifier state tests', () {
    test('29.01 — starts as initial', () {
      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
        assign: mockAssign,
        unassign: mockUnassign,
      );
      expect(notifier.state, isA<TaskListStateInitial>());
    });

    test('29.03 — loadTasks transitions initial → loading → success when tasks exist', () async {
      final task = _task();
      when(() => mockGet(_projectId)).thenAnswer((_) async => [task]);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
        assign: mockAssign,
        unassign: mockUnassign,
      );

      final states = <TaskListState>[];
      notifier.addListener((state) => states.add(state));

      await notifier.loadTasks();

      expect(states, [
        isA<TaskListStateInitial>(),
        isA<TaskListStateLoading>(),
        isA<TaskListStateSuccess>(),
      ]);

      final success = states[2] as TaskListStateSuccess;
      expect(success.tasks, equals([task]));
      expect(success.filter, equals(const TaskFilter.empty()));
    });

    test('29.03 — loadTasks transitions to empty when no tasks exist', () async {
      when(() => mockGet(_projectId)).thenAnswer((_) async => []);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
        assign: mockAssign,
        unassign: mockUnassign,
      );

      final states = <TaskListState>[];
      notifier.addListener((state) => states.add(state));

      await notifier.loadTasks();

      expect(states, [
        isA<TaskListStateInitial>(),
        isA<TaskListStateLoading>(),
        isA<TaskListStateEmpty>(),
      ]);
    });

    test('29.03 — loadTasks transitions to error when usecase throws', () async {
      when(() => mockGet(_projectId)).thenThrow(Exception('Connection failure'));

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
        assign: mockAssign,
        unassign: mockUnassign,
      );

      final states = <TaskListState>[];
      notifier.addListener((state) => states.add(state));

      await notifier.loadTasks();

      expect(states, [
        isA<TaskListStateInitial>(),
        isA<TaskListStateLoading>(),
        isA<TaskListStateError>(),
      ]);

      final error = states[2] as TaskListStateError;
      expect(error.message, contains('Connection failure'));
    });

    test('29.04 — refreshTasks transitions success → refreshing → success', () async {
      final task1 = _task(id: 't_1');
      final task2 = _task(id: 't_2');
      when(() => mockGet(_projectId)).thenAnswer((_) async => [task1, task2]);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
        assign: mockAssign,
        unassign: mockUnassign,
      );

      await notifier.loadTasks();

      final states = <TaskListState>[];
      notifier.addListener((state) => states.add(state));

      await notifier.refreshTasks();

      expect(states, [
        isA<TaskListStateSuccess>(),
        isA<TaskListStateRefreshing>(),
        isA<TaskListStateSuccess>(),
      ]);

      final success = states[2] as TaskListStateSuccess;
      expect(success.tasks, equals([task1, task2]));
    });

    test('29.05 — createTask prepends a task to success list', () async {
      final existing = _task(id: 't_existing');
      final created = _task(id: 't_new', title: 'New Task');

      when(() => mockGet(_projectId)).thenAnswer((_) async => [existing]);
      when(() => mockCreate(any())).thenAnswer((_) async => created);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
        assign: mockAssign,
        unassign: mockUnassign,
      );

      await notifier.loadTasks();
      await notifier.createTask(created);

      final success = notifier.state as TaskListStateSuccess;
      expect(success.tasks, equals([created, existing]));
    });

    test('29.06 — updateTask replaces task in-place', () async {
      final oldTask = _task(id: 't_1', title: 'Old Title');
      final updatedTask = _task(id: 't_1', title: 'New Title');

      when(() => mockGet(_projectId)).thenAnswer((_) async => [oldTask]);
      when(() => mockUpdate(any())).thenAnswer((_) async => updatedTask);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
        assign: mockAssign,
        unassign: mockUnassign,
      );

      await notifier.loadTasks();
      await notifier.updateTask(updatedTask);

      final success = notifier.state as TaskListStateSuccess;
      expect(success.tasks, equals([updatedTask]));
    });

    test('29.07 — deleteTask removes task and transitions to empty if last task is removed', () async {
      final task = _task(id: 't_1');
      when(() => mockGet(_projectId)).thenAnswer((_) async => [task]);
      when(() => mockDelete(any())).thenAnswer((_) async => {});

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
        assign: mockAssign,
        unassign: mockUnassign,
      );

      await notifier.loadTasks();
      await notifier.deleteTask('t_1');

      expect(notifier.state, isA<TaskListStateEmpty>());
    });

    test('29.08 — updateStatus calls updateTask usecase with updated status', () async {
      final oldTask = _task(id: 't_1', status: TaskStatus.todo);
      final updatedTask = _task(id: 't_1', status: TaskStatus.inProgress);

      when(() => mockGet(_projectId)).thenAnswer((_) async => [oldTask]);
      when(() => mockUpdate(any())).thenAnswer((_) async => updatedTask);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
        assign: mockAssign,
        unassign: mockUnassign,
      );

      await notifier.loadTasks();
      await notifier.updateStatus('t_1', TaskStatus.inProgress);

      verify(() => mockUpdate(any(that: isA<Task>()))).called(1);
      final success = notifier.state as TaskListStateSuccess;
      expect(success.tasks.first.status, equals(TaskStatus.inProgress));
    });

    test('29.09 — updatePriority calls updateTask usecase with updated priority', () async {
      final oldTask = _task(id: 't_1', priority: TaskPriority.low);
      final updatedTask = _task(id: 't_1', priority: TaskPriority.urgent);

      when(() => mockGet(_projectId)).thenAnswer((_) async => [oldTask]);
      when(() => mockUpdate(any())).thenAnswer((_) async => updatedTask);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
        assign: mockAssign,
        unassign: mockUnassign,
      );

      await notifier.loadTasks();
      await notifier.updatePriority('t_1', TaskPriority.urgent);

      verify(() => mockUpdate(any(that: isA<Task>()))).called(1);
      final success = notifier.state as TaskListStateSuccess;
      expect(success.tasks.first.priority, equals(TaskPriority.urgent));
    });

    test('29.10 — assignTask calls assignTaskUsecase and updates list', () async {
      final oldTask = _task(id: 't_1', assigneeId: null);
      final updatedTask = _task(id: 't_1', assigneeId: 'u_10');

      when(() => mockGet(_projectId)).thenAnswer((_) async => [oldTask]);
      when(() => mockAssign(any(), any())).thenAnswer((_) async => updatedTask);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
        assign: mockAssign,
        unassign: mockUnassign,
      );

      await notifier.loadTasks();
      await notifier.assignTask('t_1', 'u_10');

      verify(() => mockAssign('t_1', 'u_10')).called(1);
      final success = notifier.state as TaskListStateSuccess;
      expect(success.tasks.first.assigneeId, equals('u_10'));
    });

    test('29.11 — unassignTask calls unassignTaskUsecase and updates list', () async {
      final oldTask = _task(id: 't_1', assigneeId: 'u_10');
      final updatedTask = _task(id: 't_1', assigneeId: null);

      when(() => mockGet(_projectId)).thenAnswer((_) async => [oldTask]);
      when(() => mockUnassign(any())).thenAnswer((_) async => updatedTask);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
        assign: mockAssign,
        unassign: mockUnassign,
      );

      await notifier.loadTasks();
      await notifier.unassignTask('t_1');

      verify(() => mockUnassign('t_1')).called(1);
      final success = notifier.state as TaskListStateSuccess;
      expect(success.tasks.first.assigneeId, isNull);
    });

    test('filters - setFilter updates the active filter in state', () async {
      final task = _task();
      when(() => mockGet(_projectId)).thenAnswer((_) async => [task]);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
        assign: mockAssign,
        unassign: mockUnassign,
      );

      await notifier.loadTasks();

      const newFilter = TaskFilter(status: TaskStatus.inProgress);
      notifier.setFilter(newFilter);

      final success = notifier.state as TaskListStateSuccess;
      expect(success.filter, equals(newFilter));
    });
  });
}
