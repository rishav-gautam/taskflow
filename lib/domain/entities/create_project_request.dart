import 'package:equatable/equatable.dart';
import 'enums.dart';
import 'project.dart';

/// 25.01 — Immutable request object capturing the user's intent to create a
/// project.
///
/// Decouples the create form from the full [Project] entity: the identifier and
/// creation timestamp are assigned by the business layer (via [toProject]),
/// never by the UI. A newly created project always starts with zero tasks and
/// an [ProjectStatus.active] status unless overridden.
class CreateProjectRequest extends Equatable {
  final String name;
  final String description;
  final String orgId;
  final ProjectStatus status;

  const CreateProjectRequest({
    required this.name,
    required this.description,
    required this.orgId,
    this.status = ProjectStatus.active,
  });

  /// Builds a [Project] from this request using the [id] and [createdAt]
  /// supplied by the business layer.
  Project toProject({required String id, required DateTime createdAt}) {
    return Project(
      id: id,
      orgId: orgId,
      name: name,
      description: description,
      taskCount: 0,
      status: status,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [name, description, orgId, status];
}
