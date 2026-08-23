import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/entities/enums.dart';

class StatusBadge extends StatelessWidget {
  final TaskStatus? taskStatus;
  final ProjectStatus? projectStatus;
  final String? customLabel;
  final Color? customColor;
  final IconData? customIcon;
  final double fontSize;
  final double iconSize;

  const StatusBadge({
    super.key,
    this.taskStatus,
    this.projectStatus,
    this.customLabel,
    this.customColor,
    this.customIcon,
    this.fontSize = 11,
    this.iconSize = 12,
  }) : assert(
          taskStatus != null || projectStatus != null || customLabel != null,
          'Either taskStatus, projectStatus, or customLabel must be provided',
        );

  const StatusBadge.task({
    super.key,
    required TaskStatus status,
    this.fontSize = 11,
    this.iconSize = 12,
  })  : taskStatus = status,
        projectStatus = null,
        customLabel = null,
        customColor = null,
        customIcon = null;

  const StatusBadge.project({
    super.key,
    required ProjectStatus status,
    this.fontSize = 11,
    this.iconSize = 12,
  })  : projectStatus = status,
        taskStatus = null,
        customLabel = null,
        customColor = null,
        customIcon = null;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = _resolveAttributes();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: iconSize, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  (String, Color, IconData?) _resolveAttributes() {
    if (taskStatus != null) {
      final color = switch (taskStatus!) {
        TaskStatus.todo => AppTheme.statusTodo,
        TaskStatus.inProgress => AppTheme.statusInProgress,
        TaskStatus.review => AppTheme.statusReview,
        TaskStatus.done => AppTheme.statusDone,
      };
      final icon = switch (taskStatus!) {
        TaskStatus.todo => Icons.radio_button_unchecked,
        TaskStatus.inProgress => Icons.hourglass_top_rounded,
        TaskStatus.review => Icons.rate_review_outlined,
        TaskStatus.done => Icons.check_circle_outline_rounded,
      };
      return (taskStatus!.label, color, icon);
    }
    if (projectStatus != null) {
      final color = switch (projectStatus!) {
        ProjectStatus.active => AppTheme.statusInProgress,
        ProjectStatus.completed => AppTheme.statusDone,
        ProjectStatus.archived => AppTheme.statusTodo,
      };
      return (projectStatus!.label, color, null);
    }
    return (
      customLabel ?? '',
      customColor ?? Colors.grey,
      customIcon,
    );
  }
}
