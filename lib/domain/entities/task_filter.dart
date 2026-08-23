import 'package:equatable/equatable.dart';
import 'enums.dart';
import 'task.dart';

/// 28.01 — TaskFilter value object.
///
/// Contains status, priority, assigneeId, and date range filters, along with
/// pure business logic for applying them to a list of tasks.
class TaskFilter extends Equatable {
  final TaskStatus? status;
  final TaskPriority? priority;
  final String? assigneeId;
  final DateTime? dueDateFrom;
  final DateTime? dueDateTo;

  const TaskFilter({
    this.status,
    this.priority,
    this.assigneeId,
    this.dueDateFrom,
    this.dueDateTo,
  });

  /// 28.07 — Clear filters (returns an empty filter).
  const TaskFilter.empty()
      : status = null,
        priority = null,
        assigneeId = null,
        dueDateFrom = null,
        dueDateTo = null;

  /// Returns true if this filter is empty (has no active filters).
  bool get isEmpty =>
      status == null &&
      priority == null &&
      assigneeId == null &&
      dueDateFrom == null &&
      dueDateTo == null;

  bool get isNotEmpty => !isEmpty;

  @override
  List<Object?> get props => [
        status,
        priority,
        assigneeId,
        dueDateFrom,
        dueDateTo,
      ];

  TaskFilter copyWith({
    TaskStatus? status,
    bool clearStatus = false,
    TaskPriority? priority,
    bool clearPriority = false,
    String? assigneeId,
    bool clearAssigneeId = false,
    DateTime? dueDateFrom,
    bool clearDueDateFrom = false,
    DateTime? dueDateTo,
    bool clearDueDateTo = false,
  }) {
    return TaskFilter(
      status: clearStatus ? null : (status ?? this.status),
      priority: clearPriority ? null : (priority ?? this.priority),
      assigneeId: clearAssigneeId ? null : (assigneeId ?? this.assigneeId),
      dueDateFrom: clearDueDateFrom ? null : (dueDateFrom ?? this.dueDateFrom),
      dueDateTo: clearDueDateTo ? null : (dueDateTo ?? this.dueDateTo),
    );
  }

  /// 28.02 — 28.06 — Combined pure filtering logic.
  ///
  /// Applies this filter to a list of tasks and returns the filtered sublist.
  List<Task> apply(List<Task> tasks) {
    if (isEmpty) return tasks;

    return tasks.where((task) {
      // 28.02 — Status filter logic
      if (status != null && task.status != status) {
        return false;
      }
      // 28.03 — Priority filter logic
      if (priority != null && task.priority != priority) {
        return false;
      }
      // 28.04 — Assignee filter logic
      if (assigneeId != null && task.assigneeId != assigneeId) {
        return false;
      }
      // 28.05 — Date-range logic (normalized to date only to ignore time differences)
      if (dueDateFrom != null) {
        final taskDate = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
        final fromDate = DateTime(dueDateFrom!.year, dueDateFrom!.month, dueDateFrom!.day);
        if (taskDate.isBefore(fromDate)) {
          return false;
        }
      }
      if (dueDateTo != null) {
        final taskDate = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
        final toDate = DateTime(dueDateTo!.year, dueDateTo!.month, dueDateTo!.day);
        if (taskDate.isAfter(toDate)) {
          return false;
        }
      }
      return true;
    }).toList();
  }
}
