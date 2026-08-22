import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/usecases.dart';
import 'project_list_state.dart';

/// Manages the project list lifecycle: load, refresh, CRUD operations.
///
/// State transitions:
///   initial → loading → success | empty | error
///   success → refreshing → success | empty | error
///   * → loading (on explicit reload)
class ProjectNotifier extends StateNotifier<ProjectListState> {
  final GetProjectsUseCase _getProjectsUseCase;
  final CreateProjectUseCase _createProjectUseCase;
  final UpdateProjectUseCase _updateProjectUseCase;
  final DeleteProjectUseCase _deleteProjectUseCase;
  final String _orgId;

  ProjectNotifier({
    required GetProjectsUseCase getProjectsUseCase,
    required CreateProjectUseCase createProjectUseCase,
    required UpdateProjectUseCase updateProjectUseCase,
    required DeleteProjectUseCase deleteProjectUseCase,
    required String orgId,
  })  : _getProjectsUseCase = getProjectsUseCase,
        _createProjectUseCase = createProjectUseCase,
        _updateProjectUseCase = updateProjectUseCase,
        _deleteProjectUseCase = deleteProjectUseCase,
        _orgId = orgId,
        super(const ProjectListState.initial());

  // ---------------------------------------------------------------------------
  // 22.03 — Load projects
  // ---------------------------------------------------------------------------

  /// Fetches the list of projects for the given organization, transitioning
  /// through [loading] → [success] | [empty] | [error].
  Future<void> loadProjects() async {
    state = const ProjectListState.loading();
    await _fetchProjects();
  }

  // ---------------------------------------------------------------------------
  // 22.04 — Refresh projects
  // ---------------------------------------------------------------------------

  /// Silently refreshes the list while keeping existing data visible, then
  /// transitions through [refreshing] → [success] | [empty] | [error].
  Future<void> refreshProjects() async {
    final currentProjects = _currentProjects();
    state = ProjectListState.refreshing(currentProjects);
    await _fetchProjects();
  }

  // ---------------------------------------------------------------------------
  // 22.05 — Create project
  // ---------------------------------------------------------------------------

  /// Creates a new project. On success, prepends it to the current list
  /// without triggering a full reload.
  Future<void> createProject(Project project) async {
    try {
      final created = await _createProjectUseCase(project);
      final updated = [created, ..._currentProjects()];
      state = ProjectListState.success(updated);
    } on Exception catch (e) {
      state = ProjectListState.error(ErrorMapper.mapToUserMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // 22.06 — Update project
  // ---------------------------------------------------------------------------

  /// Updates an existing project in-place within the current list.
  Future<void> updateProject(Project project) async {
    try {
      final updated = await _updateProjectUseCase(project);
      final list = _currentProjects()
          .map((p) => p.id == updated.id ? updated : p)
          .toList();
      state = list.isEmpty
          ? const ProjectListState.empty()
          : ProjectListState.success(list);
    } on Exception catch (e) {
      state = ProjectListState.error(ErrorMapper.mapToUserMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // 22.07 — Delete project
  // ---------------------------------------------------------------------------

  /// Deletes a project and removes it from the current list. Transitions to
  /// [empty] if no projects remain after deletion.
  Future<void> deleteProject(String projectId) async {
    try {
      await _deleteProjectUseCase(projectId);
      final remaining =
          _currentProjects().where((p) => p.id != projectId).toList();
      state = remaining.isEmpty
          ? const ProjectListState.empty()
          : ProjectListState.success(remaining);
    } on Exception catch (e) {
      state = ProjectListState.error(ErrorMapper.mapToUserMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  /// Returns the current project list if in success or refreshing state.
  List<Project> _currentProjects() {
    final s = state;
    return switch (s) {
      ProjectListStateSuccess(:final projects) => projects,
      ProjectListStateRefreshing(:final projects) => projects,
      _ => const [],
    };
  }

  /// Core fetch logic — shared between [loadProjects] and [refreshProjects].
  Future<void> _fetchProjects() async {
    try {
      final projects = await _getProjectsUseCase(_orgId);
      state = projects.isEmpty
          ? const ProjectListState.empty()
          : ProjectListState.success(projects);
    } on Exception catch (e) {
      state = ProjectListState.error(ErrorMapper.mapToUserMessage(e));
    }
  }
}
