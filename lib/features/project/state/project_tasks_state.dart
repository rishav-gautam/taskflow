import '../../../domain/entities/entities.dart';

/// State for tasks loaded within a project detail view.
sealed class ProjectTasksState {
  const ProjectTasksState();

  const factory ProjectTasksState.initial() = ProjectTasksStateInitial;
  const factory ProjectTasksState.loading() = ProjectTasksStateLoading;
  const factory ProjectTasksState.success(List<Task> tasks) = ProjectTasksStateSuccess;
  const factory ProjectTasksState.empty() = ProjectTasksStateEmpty;
  const factory ProjectTasksState.error(String message) = ProjectTasksStateError;
}

final class ProjectTasksStateInitial extends ProjectTasksState {
  const ProjectTasksStateInitial();
}

final class ProjectTasksStateLoading extends ProjectTasksState {
  const ProjectTasksStateLoading();
}

final class ProjectTasksStateSuccess extends ProjectTasksState {
  const ProjectTasksStateSuccess(this.tasks);
  final List<Task> tasks;
}

final class ProjectTasksStateEmpty extends ProjectTasksState {
  const ProjectTasksStateEmpty();
}

final class ProjectTasksStateError extends ProjectTasksState {
  const ProjectTasksStateError(this.message);
  final String message;
}
