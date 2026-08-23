import '../entities/enums.dart';

/// 34.01 — UpdateTaskRequest represents request parameters for task updating.
class UpdateTaskRequest {
  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime dueDate;
  final String? assigneeId;

  UpdateTaskRequest({
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.dueDate,
    this.assigneeId,
  });

  /// Validates that title is not empty.
  bool isValid() {
    return title.trim().isNotEmpty;
  }
}
