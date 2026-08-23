import '../../../domain/entities/entities.dart';

/// 29.01 — TaskListState sealed class.
///
/// Models all possible states of a task list: initial, loading, success (with
/// active filter), empty, error, and refreshing.
sealed class TaskListState {
  const TaskListState();

  const factory TaskListState.initial() = TaskListStateInitial;
  const factory TaskListState.loading() = TaskListStateLoading;
  const factory TaskListState.success(List<Task> tasks, TaskFilter filter) =
      TaskListStateSuccess;
  const factory TaskListState.empty() = TaskListStateEmpty;
  const factory TaskListState.error(String message) = TaskListStateError;
  const factory TaskListState.refreshing(List<Task> tasks, TaskFilter filter) =
      TaskListStateRefreshing;
}

final class TaskListStateInitial extends TaskListState {
  const TaskListStateInitial();
}

final class TaskListStateLoading extends TaskListState {
  const TaskListStateLoading();
}

final class TaskListStateSuccess extends TaskListState {
  const TaskListStateSuccess(this.tasks, this.filter);
  final List<Task> tasks;
  final TaskFilter filter;
}

final class TaskListStateEmpty extends TaskListState {
  const TaskListStateEmpty();
}

final class TaskListStateError extends TaskListState {
  const TaskListStateError(this.message);
  final String message;
}

final class TaskListStateRefreshing extends TaskListState {
  const TaskListStateRefreshing(this.tasks, this.filter);
  final List<Task> tasks;
  final TaskFilter filter;
}
