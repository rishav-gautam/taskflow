import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/task.dart';

part 'task_model.freezed.dart';
part 'task_model.g.dart';

TaskStatus _statusFromJson(String json) => TaskStatus.fromJson(json);
String _statusToJson(TaskStatus status) => status.toJson();

TaskPriority _priorityFromJson(String json) => TaskPriority.fromJson(json);
String _priorityToJson(TaskPriority priority) => priority.toJson();

DateTime _dueDateFromJson(String json) => DateTime.parse(json);
String _dueDateToJson(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

@freezed
class TaskModel with _$TaskModel {
  const factory TaskModel({
    required String id,
    @JsonKey(name: 'project_id') required String projectId,
    required String title,
    required String description,
    @JsonKey(
      name: 'status',
      fromJson: _statusFromJson,
      toJson: _statusToJson,
    )
    required TaskStatus status,
    @JsonKey(
      name: 'priority',
      fromJson: _priorityFromJson,
      toJson: _priorityToJson,
    )
    required TaskPriority priority,
    @JsonKey(name: 'assignee_id') String? assigneeId,
    @JsonKey(
      name: 'due_date',
      fromJson: _dueDateFromJson,
      toJson: _dueDateToJson,
    )
    required DateTime dueDate,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _TaskModel;

  const TaskModel._();

  factory TaskModel.fromJson(Map<String, dynamic> json) =>
      _$TaskModelFromJson(json);

  Task toDomain() => Task(
        id: id,
        projectId: projectId,
        title: title,
        description: description,
        status: status,
        priority: priority,
        assigneeId: assigneeId,
        dueDate: dueDate,
        createdAt: createdAt,
      );

  factory TaskModel.fromDomain(Task domain) => TaskModel(
        id: domain.id,
        projectId: domain.projectId,
        title: domain.title,
        description: domain.description,
        status: domain.status,
        priority: domain.priority,
        assigneeId: domain.assigneeId,
        dueDate: domain.dueDate,
        createdAt: domain.createdAt,
      );
}
