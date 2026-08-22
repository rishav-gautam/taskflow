import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/comment.dart';

part 'comment_model.freezed.dart';
part 'comment_model.g.dart';

@freezed
class CommentModel with _$CommentModel {
  const factory CommentModel({
    required String id,
    @JsonKey(name: 'task_id') required String taskId,
    @JsonKey(name: 'user_id') required String userId,
    required String content,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _CommentModel;

  const CommentModel._();

  factory CommentModel.fromJson(Map<String, dynamic> json) =>
      _$CommentModelFromJson(json);

  Comment toDomain() => Comment(
        id: id,
        taskId: taskId,
        userId: userId,
        content: content,
        createdAt: createdAt,
      );

  factory CommentModel.fromDomain(Comment domain) => CommentModel(
        id: domain.id,
        taskId: domain.taskId,
        userId: domain.userId,
        content: domain.content,
        createdAt: domain.createdAt,
      );
}
