import '../entities/enums.dart';

/// 33.01 — CreateTaskRequest represents request parameters for task creation.
class CreateTaskRequest {
  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime dueDate;
  final String? assigneeId;

  CreateTaskRequest({
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.dueDate,
    this.assigneeId,
  });

  /// 33.03 — Validates that title is not empty.
  bool isValid() {
    return title.trim().isNotEmpty;
  }
}
