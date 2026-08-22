import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/providers.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../domain/usecases/usecases.dart';
import 'project_tasks_state.dart';

/// Manages the task list for a single project in the details view.
///
/// Scoped per projectId via `.family`.
class ProjectTasksNotifier extends StateNotifier<ProjectTasksState> {
  final GetTasksUseCase _getTasksUseCase;
  final String _projectId;

  ProjectTasksNotifier({
    required GetTasksUseCase getTasksUseCase,
    required String projectId,
  })  : _getTasksUseCase = getTasksUseCase,
        _projectId = projectId,
        super(const ProjectTasksState.initial());

  /// Loads the task list for the current project.
  Future<void> loadTasks() async {
    state = const ProjectTasksState.loading();
    try {
      final tasks = await _getTasksUseCase(_projectId);
      state = tasks.isEmpty
          ? const ProjectTasksState.empty()
          : ProjectTasksState.success(tasks);
    } on Exception catch (e) {
      state = ProjectTasksState.error(ErrorMapper.mapToUserMessage(e));
    }
  }
}

/// Provides a [ProjectTasksNotifier] scoped per projectId.
/// Usage: ref.watch(projectTasksNotifierProvider('p_1'))
final projectTasksNotifierProvider =
    StateNotifierProvider.family<ProjectTasksNotifier, ProjectTasksState, String>(
  (ref, projectId) => ProjectTasksNotifier(
    getTasksUseCase: ref.watch(getTasksUseCaseProvider),
    projectId: projectId,
  ),
);

// ---------------------------------------------------------------------------
// Additional providers needed on the details page:
// GetProjectUseCase and AuthorizationService are already declared
// in providers.dart. We re-export their provider names here for clarity.
// ---------------------------------------------------------------------------
