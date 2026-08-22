import '../../../domain/entities/entities.dart';

/// 25.05 — Represents the lifecycle of a single project-creation submission.
///
/// Transitions: idle → submitting → success | error
sealed class CreateProjectState {
  const CreateProjectState();

  const factory CreateProjectState.idle() = CreateProjectIdle;
  const factory CreateProjectState.submitting() = CreateProjectSubmitting;
  const factory CreateProjectState.success(Project project) =
      CreateProjectSuccess;
  const factory CreateProjectState.error(String message) = CreateProjectError;
}

/// No submission in progress — the form is editable.
final class CreateProjectIdle extends CreateProjectState {
  const CreateProjectIdle();
}

/// A create request is in flight.
final class CreateProjectSubmitting extends CreateProjectState {
  const CreateProjectSubmitting();
}

/// The project was created successfully.
final class CreateProjectSuccess extends CreateProjectState {
  const CreateProjectSuccess(this.project);
  final Project project;
}

/// Submission failed with a user-facing [message].
final class CreateProjectError extends CreateProjectState {
  const CreateProjectError(this.message);
  final String message;
}
