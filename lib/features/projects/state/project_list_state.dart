import '../../../domain/entities/entities.dart';

/// Represents the state of the project list and individual project operations.
sealed class ProjectListState {
  const ProjectListState();

  const factory ProjectListState.initial() = ProjectListStateInitial;
  const factory ProjectListState.loading() = ProjectListStateLoading;
  const factory ProjectListState.success(List<Project> projects) = ProjectListStateSuccess;
  const factory ProjectListState.empty() = ProjectListStateEmpty;
  const factory ProjectListState.refreshing(List<Project> projects) = ProjectListStateRefreshing;
  const factory ProjectListState.error(String message) = ProjectListStateError;
}

/// Initial state before any load has been triggered.
final class ProjectListStateInitial extends ProjectListState {
  const ProjectListStateInitial();
}

/// A full-screen loading spinner while the first fetch is in flight.
final class ProjectListStateLoading extends ProjectListState {
  const ProjectListStateLoading();
}

/// Projects loaded successfully with at least one project.
final class ProjectListStateSuccess extends ProjectListState {
  const ProjectListStateSuccess(this.projects);
  final List<Project> projects;
}

/// No projects exist in the organization.
final class ProjectListStateEmpty extends ProjectListState {
  const ProjectListStateEmpty();
}

/// Showing stale data while a silent background refresh is running.
final class ProjectListStateRefreshing extends ProjectListState {
  const ProjectListStateRefreshing(this.projects);
  final List<Project> projects;
}

/// Loading failed with an error message. Displayed projects list is gone.
final class ProjectListStateError extends ProjectListState {
  const ProjectListStateError(this.message);
  final String message;
}
