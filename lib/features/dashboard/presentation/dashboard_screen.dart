import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../domain/entities/entities.dart';
import '../../notifications/state/notification_notifier.dart';
import '../../notifications/state/notification_state.dart';
import '../domain/dashboard_summary.dart';
import '../state/dashboard_notifier.dart';
import '../state/dashboard_state.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
      appBar: AppBar(
        title: const Text('Dashboard', style: TextStyle(fontWeight: FontWeight.w700)),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back to Projects',
          onPressed: () => context.go('/'),
        ),
        actions: [

          Consumer(
            builder: (context, ref, _) {
              final notificationState = ref.watch(notificationNotifierProvider);
              final unreadCount = switch (notificationState) {
                NotificationStateSuccess(:final unreadCount) => unreadCount,
                _ => 0,
              };

              return IconButton(
                key: const Key('dashboard_notifications_button'),
                icon: Badge.count(
                  count: unreadCount,
                  isLabelVisible: unreadCount > 0,
                  child: const Icon(Icons.notifications_none_rounded),
                ),
                tooltip: 'Notifications',
                onPressed: () => context.go('/notifications'),
              );
            },
          ),
          IconButton(
            key: const Key('dashboard_refresh_button'),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Dashboard',
            onPressed: () => ref.read(dashboardNotifierProvider.notifier).refresh(),
          ),
          IconButton(
            key: const Key('dashboard_debug_button'),
            icon: const Icon(Icons.bug_report_outlined),
            tooltip: 'Debug Settings',
            onPressed: () => context.push('/debug'),
          ),
        ],
      ),
      body: ResponsiveContainer(
        maxWidth: 1100,
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: switch (state) {
                DashboardStateInitial() || DashboardStateLoading() =>
                  const Center(child: CircularProgressIndicator()),
                DashboardStateError(:final message) => _buildErrorView(context, ref, message, isDark),
                DashboardStateSuccess(:final summary) => _buildContentView(context, ref, summary, isDark),
                DashboardStateRefreshing(:final summary) => _buildContentView(context, ref, summary, isDark),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(BuildContext context, WidgetRef ref, String message, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: AppTheme.statusTodo, size: 56),
            const SizedBox(height: 16),
            Text(
              'Failed to load dashboard',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              key: const Key('dashboard_retry_button'),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              onPressed: () => ref.read(dashboardNotifierProvider.notifier).loadDashboard(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentView(BuildContext context, WidgetRef ref, DashboardSummary summary, bool isDark) {
    final today = DateFormat('EEEE, MMMM d').format(DateTime.now());

    return RefreshIndicator(
      onRefresh: () => ref.read(dashboardNotifierProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Greeting & Date Header
          Text(
            today,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Workspace Overview',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                ),
          ),
          const SizedBox(height: 16),

          // Overdue Tasks Alert (if any)
          if (summary.overdueTaskCount > 0) ...[
            _buildOverdueAlert(context, summary.overdueTaskCount),
            const SizedBox(height: 16),
          ],

          // Metrics Overview Grid
          _buildMetricsGrid(context, summary, isDark),
          const SizedBox(height: 24),

          // Recent Projects Section
          _buildSectionTitle(context, 'Recent Projects (${summary.projectCount})', isDark, onSeeAll: () {
            context.go('/');
          }),
          const SizedBox(height: 8),
          if (summary.recentProjects.isEmpty)
            _buildEmptyState('No active projects', isDark)
          else
            ...summary.recentProjects.take(3).map((p) => _buildProjectCard(context, p, isDark)),

          const SizedBox(height: 24),

          // My Tasks Section
          _buildSectionTitle(context, 'Assigned to Me (${summary.myTaskCount})', isDark),
          const SizedBox(height: 8),
          if (summary.myTasks.isEmpty)
            _buildEmptyState('No tasks assigned to you', isDark)
          else
            ...summary.myTasks.take(5).map((t) => _buildTaskCard(context, t, isDark)),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildOverdueAlert(BuildContext context, int count) {
    return Container(
      key: const Key('overdue_alert_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.statusTodo.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.statusTodo.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppTheme.statusTodo, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$count ${count == 1 ? 'task is' : 'tasks are'} overdue! Action required.',
              style: const TextStyle(
                color: AppTheme.statusTodo,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(BuildContext context, DashboardSummary summary, bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 5 : 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildMetricCard(
              context,
              key: 'metric_projects',
              title: 'Projects',
              value: '${summary.projectCount}',
              icon: Icons.folder_outlined,
              color: isDark ? AppTheme.darkPrimaryLight : AppTheme.lightPrimaryDark,
              isDark: isDark,
              width: (constraints.maxWidth - (crossAxisCount - 1) * 12) / crossAxisCount,
            ),
            _buildMetricCard(
              context,
              key: 'metric_tasks',
              title: 'Total Tasks',
              value: '${summary.totalTaskCount}',
              icon: Icons.assignment_outlined,
              color: isDark ? AppTheme.darkPrimary : AppTheme.lightAccent,
              isDark: isDark,
              width: (constraints.maxWidth - (crossAxisCount - 1) * 12) / crossAxisCount,
            ),
            _buildMetricCard(
              context,
              key: 'metric_my_tasks',
              title: 'My Tasks',
              value: '${summary.myTaskCount}',
              icon: Icons.person_pin_circle_outlined,
              color: Colors.amber.shade800,
              isDark: isDark,
              width: (constraints.maxWidth - (crossAxisCount - 1) * 12) / crossAxisCount,
            ),
            _buildMetricCard(
              context,
              key: 'metric_completed',
              title: 'Completed',
              value: '${summary.completedTaskCount}',
              icon: Icons.task_alt_outlined,
              color: AppTheme.statusDone,
              isDark: isDark,
              width: (constraints.maxWidth - (crossAxisCount - 1) * 12) / crossAxisCount,
            ),
            _buildMetricCard(
              context,
              key: 'metric_overdue',
              title: 'Overdue',
              value: '${summary.overdueTaskCount}',
              icon: Icons.warning_amber_rounded,
              color: AppTheme.statusTodo,
              isDark: isDark,
              width: crossAxisCount == 2
                  ? constraints.maxWidth
                  : (constraints.maxWidth - (crossAxisCount - 1) * 12) / crossAxisCount,
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String key,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
    required double width,
  }) {
    return Container(
      key: Key(key),
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, bool isDark, {VoidCallback? onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              ),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: const Text('View All', style: TextStyle(fontSize: 13)),
          ),
      ],
    );
  }

  Widget _buildProjectCard(BuildContext context, Project project, bool isDark) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
      ),
      color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.folder_outlined, color: AppTheme.primary, size: 20),
        ),
        title: Text(
          project.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        subtitle: Text(
          '${project.taskCount} tasks · Status: ${project.status.name}',
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.push('/projects/${project.id}'),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, Task task, bool isDark) {
    final isDone = task.status == TaskStatus.done;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
      ),
      color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(
          isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          color: isDone ? AppTheme.statusDone : AppTheme.statusInProgress,
          size: 22,
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            decoration: isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: task.dueDate != null
            ? Text(
                'Due: ${DateFormat('MMM d, y').format(task.dueDate!)} · Priority: ${task.priority.name}',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                ),
              )
            : Text(
                'Priority: ${task.priority.name}',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                ),
              ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.push('/projects/${task.projectId}/tasks/${task.id}'),
      ),
    );
  }

  Widget _buildEmptyState(String message, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
      ),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
          ),
        ),
      ),
    );
  }
}
