// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TaskModelImpl _$$TaskModelImplFromJson(Map<String, dynamic> json) =>
    _$TaskModelImpl(
      id: json['id'] as String,
      projectId: json['project_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      status: _statusFromJson(json['status'] as String),
      priority: _priorityFromJson(json['priority'] as String),
      assigneeId: json['assignee_id'] as String?,
      dueDate: _dueDateFromJson(json['due_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$TaskModelImplToJson(_$TaskModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'project_id': instance.projectId,
      'title': instance.title,
      'description': instance.description,
      'status': _statusToJson(instance.status),
      'priority': _priorityToJson(instance.priority),
      'assignee_id': instance.assigneeId,
      'due_date': _dueDateToJson(instance.dueDate),
      'created_at': instance.createdAt.toIso8601String(),
    };
