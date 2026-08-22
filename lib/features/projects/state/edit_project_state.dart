import '../../../domain/entities/entities.dart';

/// 26.04 — State model for the edit-project submit lifecycle.
///
/// Kept separate from the project-list state so a failed edit surfaces on the
/// form only, without pushing the whole list into an error state.
sealed class EditProjectState {
  const EditProjectState();
  const factory EditProjectState.idle() = EditProjectIdle;
  const factory EditProjectState.submitting() = EditProjectSubmitting;
  const factory EditProjectState.success(Project project) = EditProjectSuccess;
  const factory EditProjectState.error(String message) = EditProjectError;
}

final class EditProjectIdle extends EditProjectState {
  const EditProjectIdle();
}

final class EditProjectSubmitting extends EditProjectState {
  const EditProjectSubmitting();
}

final class EditProjectSuccess extends EditProjectState {
  const EditProjectSuccess(this.project);
  final Project project;
}

final class EditProjectError extends EditProjectState {
  const EditProjectError(this.message);
  final String message;
}
