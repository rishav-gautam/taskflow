import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/project.dart';

part 'project_model.freezed.dart';
part 'project_model.g.dart';

ProjectStatus _statusFromJson(String json) => ProjectStatus.fromJson(json);
String _statusToJson(ProjectStatus status) => status.toJson();

@freezed
class ProjectModel with _$ProjectModel {
  const factory ProjectModel({
    required String id,
    @JsonKey(name: 'org_id') required String orgId,
    required String name,
    required String description,
    @JsonKey(name: 'task_count') required int taskCount,
    @JsonKey(
      name: 'status',
      fromJson: _statusFromJson,
      toJson: _statusToJson,
    )
    required ProjectStatus status,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _ProjectModel;

  const ProjectModel._();

  factory ProjectModel.fromJson(Map<String, dynamic> json) =>
      _$ProjectModelFromJson(json);

  Project toDomain() => Project(
        id: id,
        orgId: orgId,
        name: name,
        description: description,
        taskCount: taskCount,
        status: status,
        createdAt: createdAt,
      );

  factory ProjectModel.fromDomain(Project domain) => ProjectModel(
        id: domain.id,
        orgId: domain.orgId,
        name: domain.name,
        description: domain.description,
        taskCount: domain.taskCount,
        status: domain.status,
        createdAt: domain.createdAt,
      );
}
