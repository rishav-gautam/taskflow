import 'package:equatable/equatable.dart';
import 'project.dart';

/// 26.01 — Input for editing an existing project.
///
/// Carries only the user-editable fields (name, description). Identity and
/// server-owned fields (id, orgId, taskCount, status, createdAt) are preserved
/// from the existing [Project] by the business layer via [applyTo].
class UpdateProjectRequest extends Equatable {
  final String name;
  final String description;

  const UpdateProjectRequest({
    required this.name,
    required this.description,
  });

  /// Returns [project] with the edited fields applied; all other fields
  /// (id, orgId, taskCount, status, createdAt) are preserved.
  Project applyTo(Project project) =>
      project.copyWith(name: name, description: description);

  @override
  List<Object?> get props => [name, description];
}
