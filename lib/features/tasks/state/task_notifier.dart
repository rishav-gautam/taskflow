import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/providers.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/usecases.dart';
import 'task_list_state.dart';

/// 29.02 — TaskNotifier manages the lifecycle and CRUD updates of project tasks.
///
/// Handles loading, silent refreshes, creation, updates, deletion, assigning,
/// unassigning, and in-memory filtering.
class TaskNotifier extends StateNotifier<TaskListState> {
  final GetTasksUseCase _getTasksUseCase;
  final CreateTaskUseCase _createTaskUseCase;
  final UpdateTaskUseCase _updateTaskUseCase;
  final DeleteTaskUseCase _deleteTaskUseCase;
  final AssignTaskUseCase _assignTaskUseCase;
  final UnassignTaskUseCase _unassignTaskUseCase;
  final String _projectId;

  TaskNotifier({
    required GetTasksUseCase getTasksUseCase,
    required CreateTaskUseCase createTaskUseCase,
    required UpdateTaskUseCase updateTaskUseCase,
    required DeleteTaskUseCase deleteTaskUseCase,
    required AssignTaskUseCase assignTaskUseCase,
    required UnassignTaskUseCase unassignTaskUseCase,
    required String projectId,
  })  : _getTasksUseCase = getTasksUseCase,
        _createTaskUseCase = createTaskUseCase,
        _updateTaskUseCase = updateTaskUseCase,
        _deleteTaskUseCase = deleteTaskUseCase,
        _assignTaskUseCase = assignTaskUseCase,
        _unassignTaskUseCase = unassignTaskUseCase,
        _projectId = projectId,
        super(const TaskListState.initial());

  // ---------------------------------------------------------------------------
  // 29.03 — Load tasks
  // ---------------------------------------------------------------------------
  Future<void> loadTasks() async {
    state = const TaskListState.loading();
    await _fetchTasks();
  }

  // ---------------------------------------------------------------------------
  // 29.04 — Refresh tasks
  // ---------------------------------------------------------------------------
  Future<void> refreshTasks() async {
    final currentTasks = _currentTasks();
    final currentFilter = _currentFilter();
    state = TaskListState.refreshing(currentTasks, currentFilter);
    await _fetchTasks();
  }

  // ---------------------------------------------------------------------------
  // 28.06 / 28.07 — Task Filter Set & Clear
  // ---------------------------------------------------------------------------
  void setFilter(TaskFilter filter) {
    final s = state;
    if (s is TaskListStateSuccess) {
      state = TaskListState.success(s.tasks, filter);
    } else if (s is TaskListStateRefreshing) {
      state = TaskListState.refreshing(s.tasks, filter);
    } else if (s is TaskListStateEmpty) {
      state = TaskListState.success(const [], filter);
    }
  }

  void clearFilter() {
    setFilter(const TaskFilter.empty());
  }

  // ---------------------------------------------------------------------------
  // 29.05 — Create task
  // ---------------------------------------------------------------------------
  Future<void> createTask(Task task) async {
    try {
      final created = await _createTaskUseCase(task);
      final list = [created, ..._currentTasks()];
      state = TaskListState.success(list, _currentFilter());
    } on Exception catch (e) {
      state = TaskListState.error(ErrorMapper.mapToUserMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // 29.06 — Update task
  // ---------------------------------------------------------------------------
  Future<void> updateTask(Task task) async {
    try {
      final updated = await _updateTaskUseCase(task);
      final list = _currentTasks()
          .map((t) => t.id == updated.id ? updated : t)
          .toList();
      state = list.isEmpty
          ? const TaskListState.empty()
          : TaskListState.success(list, _currentFilter());
    } on Exception catch (e) {
      state = TaskListState.error(ErrorMapper.mapToUserMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // 29.07 — Delete task
  // ---------------------------------------------------------------------------
  Future<void> deleteTask(String taskId) async {
    try {
      await _deleteTaskUseCase(taskId);
      final remaining =
          _currentTasks().where((t) => t.id != taskId).toList();
      state = remaining.isEmpty
          ? const TaskListState.empty()
          : TaskListState.success(remaining, _currentFilter());
    } on Exception catch (e) {
      state = TaskListState.error(ErrorMapper.mapToUserMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // 29.08 — Update status
  // ---------------------------------------------------------------------------
  Future<void> updateStatus(String taskId, TaskStatus status) async {
    final task = _findTask(taskId);
    if (task == null) return;
    await updateTask(task.copyWith(status: status));
  }

  // ---------------------------------------------------------------------------
  // 29.09 — Update priority
  // ---------------------------------------------------------------------------
  Future<void> updatePriority(String taskId, TaskPriority priority) async {
    final task = _findTask(taskId);
    if (task == null) return;
    await updateTask(task.copyWith(priority: priority));
  }

  // ---------------------------------------------------------------------------
  // 29.10 — Assign task
  // ---------------------------------------------------------------------------
  Future<void> assignTask(String taskId, String assigneeId) async {
    try {
      final updated = await _assignTaskUseCase(taskId, assigneeId);
      final list = _currentTasks()
          .map((t) => t.id == updated.id ? updated : t)
          .toList();
      state = TaskListState.success(list, _currentFilter());
    } on Exception catch (e) {
      state = TaskListState.error(ErrorMapper.mapToUserMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // 29.11 — Unassign task
  // ---------------------------------------------------------------------------
  Future<void> unassignTask(String taskId) async {
    try {
      final updated = await _unassignTaskUseCase(taskId);
      final list = _currentTasks()
          .map((t) => t.id == updated.id ? updated : t)
          .toList();
      state = TaskListState.success(list, _currentFilter());
    } on Exception catch (e) {
      state = TaskListState.error(ErrorMapper.mapToUserMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // Private Helpers
  // ---------------------------------------------------------------------------

  List<Task> _currentTasks() {
    final s = state;
    return switch (s) {
      TaskListStateSuccess(:final tasks) => tasks,
      TaskListStateRefreshing(:final tasks) => tasks,
      _ => const [],
    };
  }

  TaskFilter _currentFilter() {
    final s = state;
    return switch (s) {
      TaskListStateSuccess(:final filter) => filter,
      TaskListStateRefreshing(:final filter) => filter,
      _ => const TaskFilter.empty(),
    };
  }

  Task? _findTask(String taskId) {
    final list = _currentTasks();
    for (final t in list) {
      if (t.id == taskId) return t;
    }
    return null;
  }

  Future<void> _fetchTasks() async {
    try {
      final tasks = await _getTasksUseCase(_projectId);
      final filter = _currentFilter();
      state = tasks.isEmpty
          ? const TaskListState.empty()
          : TaskListState.success(tasks, filter);
    } on Exception catch (e) {
      state = TaskListState.error(ErrorMapper.mapToUserMessage(e));
    }
  }
}

/// 29.02 — Provider exposing TaskNotifier family.
final taskNotifierProvider =
    StateNotifierProvider.family<TaskNotifier, TaskListState, String>(
  (ref, projectId) => TaskNotifier(
    getTasksUseCase: ref.watch(getTasksUseCaseProvider),
    createTaskUseCase: ref.watch(createTaskUseCaseProvider),
    updateTaskUseCase: ref.watch(updateTaskUseCaseProvider),
    deleteTaskUseCase: ref.watch(deleteTaskUseCaseProvider),
    assignTaskUseCase: ref.watch(assignTaskUseCaseProvider),
    unassignTaskUseCase: ref.watch(unassignTaskUseCaseProvider),
    projectId: projectId,
  ),
);
