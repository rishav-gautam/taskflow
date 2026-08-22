import 'package:equatable/equatable.dart';

class Notification extends Equatable {
  final String id;
  final String userId;
  final String taskId;
  final String message;
  final bool read;
  final DateTime createdAt;

  const Notification({
    required this.id,
    required this.userId,
    required this.taskId,
    required this.message,
    required this.read,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        taskId,
        message,
        read,
        createdAt,
      ];

  Notification copyWith({
    String? id,
    String? userId,
    String? taskId,
    String? message,
    bool? read,
    DateTime? createdAt,
  }) {
    return Notification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      taskId: taskId ?? this.taskId,
      message: message ?? this.message,
      read: read ?? this.read,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
