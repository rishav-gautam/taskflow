import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/notification.dart' as domain;

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

@freezed
class NotificationModel with _$NotificationModel {
  const factory NotificationModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'task_id') required String taskId,
    required String message,
    required bool read,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _NotificationModel;

  const NotificationModel._();

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  domain.Notification toDomain() => domain.Notification(
        id: id,
        userId: userId,
        taskId: taskId,
        message: message,
        read: read,
        createdAt: createdAt,
      );

  factory NotificationModel.fromDomain(domain.Notification entity) => NotificationModel(
        id: entity.id,
        userId: entity.userId,
        taskId: entity.taskId,
        message: entity.message,
        read: entity.read,
        createdAt: entity.createdAt,
      );
}
