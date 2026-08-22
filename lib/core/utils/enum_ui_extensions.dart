import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/entities/enums.dart';

extension TaskStatusUI on TaskStatus {
  Color get color => switch (this) {
        TaskStatus.todo => AppTheme.statusTodo,
        TaskStatus.inProgress => AppTheme.statusInProgress,
        TaskStatus.review => AppTheme.statusReview,
        TaskStatus.done => AppTheme.statusDone,
      };

  IconData get icon => switch (this) {
        TaskStatus.todo => Icons.radio_button_unchecked,
        TaskStatus.inProgress => Icons.hourglass_top_rounded,
        TaskStatus.review => Icons.rate_review_outlined,
        TaskStatus.done => Icons.check_circle_outline,
      };
}

extension TaskPriorityUI on TaskPriority {
  Color get color => switch (this) {
        TaskPriority.low => AppTheme.priorityLow,
        TaskPriority.medium => AppTheme.priorityMedium,
        TaskPriority.high => AppTheme.priorityHigh,
        TaskPriority.urgent => AppTheme.priorityUrgent,
      };

  IconData get icon => switch (this) {
        TaskPriority.low => Icons.arrow_downward_rounded,
        TaskPriority.medium => Icons.remove_rounded,
        TaskPriority.high => Icons.arrow_upward_rounded,
        TaskPriority.urgent => Icons.priority_high_rounded,
      };
}

extension UserRoleUI on UserRole {
  Color get color => switch (this) {
        UserRole.orgAdmin => AppTheme.primary,
        UserRole.member => AppTheme.secondary,
      };

  IconData get icon => switch (this) {
        UserRole.orgAdmin => Icons.admin_panel_settings_outlined,
        UserRole.member => Icons.person_outline,
      };
}

extension ProjectStatusUI on ProjectStatus {
  Color get color => switch (this) {
        ProjectStatus.active => AppTheme.statusInProgress,
        ProjectStatus.completed => AppTheme.statusDone,
        ProjectStatus.archived => AppTheme.statusTodo,
      };
}
