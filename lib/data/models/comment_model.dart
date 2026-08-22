import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/comment.dart';

part 'comment_model.freezed.dart';
part 'comment_model.g.dart';

@freezed
class CommentModel with _$CommentModel {
  const factory CommentModel({
    required String id,
    @JsonKey(name: 'task_id') required String taskId,
    @JsonKey(name: 'author_id') required String authorId,
    required String body,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _CommentModel;

  const CommentModel._();

  factory CommentModel.fromJson(Map<String, dynamic> json) =>
      _$CommentModelFromJson(json);

  Comment toDomain() => Comment(
        id: id,
        taskId: taskId,
        authorId: authorId,
        body: body,
        createdAt: createdAt,
      );

  factory CommentModel.fromDomain(Comment domain) => CommentModel(
        id: domain.id,
        taskId: domain.taskId,
        authorId: domain.authorId,
        body: domain.body,
        createdAt: domain.createdAt,
      );
}
