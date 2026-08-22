import 'package:equatable/equatable.dart';
import 'enums.dart';

class Project extends Equatable {
  final String id;
  final String orgId;
  final String name;
  final String description;
  final int taskCount;
  final ProjectStatus status;
  final DateTime createdAt;

  const Project({
    required this.id,
    required this.orgId,
    required this.name,
    required this.description,
    required this.taskCount,
    required this.status,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        orgId,
        name,
        description,
        taskCount,
        status,
        createdAt,
      ];

  Project copyWith({
    String? id,
    String? orgId,
    String? name,
    String? description,
    int? taskCount,
    ProjectStatus? status,
    DateTime? createdAt,
  }) {
    return Project(
      id: id ?? this.id,
      orgId: orgId ?? this.orgId,
      name: name ?? this.name,
      description: description ?? this.description,
      taskCount: taskCount ?? this.taskCount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
