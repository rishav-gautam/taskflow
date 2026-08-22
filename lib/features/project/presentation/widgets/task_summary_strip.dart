import 'package:flutter/material.dart';
import '../../../../app/theme/app_theme.dart';

/// 24.03 — Task summary counts strip.
///
/// Shows a horizontal row of four counters (Todo, In Progress, Review, Done)
/// derived from the live task list — not from the stale `project.taskCount`.
class TaskSummaryStrip extends StatelessWidget {
  const TaskSummaryStrip({
    super.key,
    required this.todo,
    required this.inProgress,
    required this.review,
    required this.done,
    required this.isDark,
  });

  final int todo;
  final int inProgress;
  final int review;
  final int done;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spacingMd,
        AppTheme.spacingMd,
        AppTheme.spacingMd,
        0,
      ),
      child: Row(
        children: [
          _CountChip(
            label: 'Todo',
            count: todo,
            color: AppTheme.statusTodo,
            isDark: isDark,
          ),
          const SizedBox(width: AppTheme.spacingSm),
          _CountChip(
            label: 'In Progress',
            count: inProgress,
            color: AppTheme.statusInProgress,
            isDark: isDark,
          ),
          const SizedBox(width: AppTheme.spacingSm),
          _CountChip(
            label: 'Review',
            count: review,
            color: AppTheme.statusReview,
            isDark: isDark,
          ),
          const SizedBox(width: AppTheme.spacingSm),
          _CountChip(
            label: 'Done',
            count: done,
            color: AppTheme.statusDone,
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({
    required this.label,
    required this.count,
    required this.color,
    required this.isDark,
  });

  final String label;
  final int count;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border:
              Border.all(color: color.withValues(alpha: 0.25), width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: color.withValues(alpha: 0.8),
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
