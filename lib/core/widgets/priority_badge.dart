import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/entities/enums.dart';

class PriorityBadge extends StatelessWidget {
  final TaskPriority priority;
  final double fontSize;
  final double iconSize;

  const PriorityBadge({
    super.key,
    required this.priority,
    this.fontSize = 11,
    this.iconSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (priority) {
      TaskPriority.low => AppTheme.priorityLow,
      TaskPriority.medium => AppTheme.priorityMedium,
      TaskPriority.high => AppTheme.priorityHigh,
      TaskPriority.urgent => AppTheme.priorityUrgent,
    };

    final icon = switch (priority) {
      TaskPriority.low => Icons.arrow_downward_rounded,
      TaskPriority.medium => Icons.remove_rounded,
      TaskPriority.high => Icons.arrow_upward_rounded,
      TaskPriority.urgent => Icons.priority_high_rounded,
    };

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
          Icon(icon, size: iconSize, color: color),
          const SizedBox(width: 4),
          Text(
            priority.label,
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
}
