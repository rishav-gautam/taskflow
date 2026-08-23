import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/di/providers.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../domain/entities/entities.dart' as domain;
import '../state/notification_notifier.dart';
import '../state/notification_state.dart';

class NotificationListScreen extends ConsumerWidget {
  const NotificationListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationNotifierProvider);
    final notifier = ref.read(notificationNotifierProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final unreadCount = switch (state) {
      NotificationStateSuccess(:final unreadCount) => unreadCount,
      _ => 0,
    };

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
      appBar: AppBar(
        title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w700)),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back to Projects',
          onPressed: () => context.go('/'),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton.icon(
              key: const Key('mark_all_read_button'),
              icon: const Icon(Icons.done_all_rounded, size: 18),
              label: const Text('Mark all read', style: TextStyle(fontSize: 13)),
              onPressed: () => notifier.markAllAsRead(),
            ),
        ],
      ),

      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: switch (state) {
              NotificationStateInitial() || NotificationStateLoading() =>
                const Center(child: CircularProgressIndicator()),
              NotificationStateError(:final message) => _buildErrorView(context, notifier, message, isDark),
              NotificationStateSuccess(:final notifications) =>
                notifications.isEmpty
                    ? _buildEmptyView(context, isDark)
                    : _buildNotificationList(context, ref, notifier, notifications, isDark),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(
    BuildContext context,
    NotificationNotifier notifier,
    String message,
    bool isDark,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: AppTheme.statusTodo, size: 56),
            const SizedBox(height: 16),
            Text(
              'Failed to load notifications',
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
              key: const Key('notification_retry_button'),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              onPressed: () => notifier.loadNotifications(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView(BuildContext context, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                shape: BoxShape.circle,
                border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 48,
                color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No notifications yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'When tasks are assigned to you, you will see notifications here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationList(
    BuildContext context,
    WidgetRef ref,
    NotificationNotifier notifier,
    List<domain.Notification> notifications,
    bool isDark,
  ) {
    return RefreshIndicator(
      onRefresh: () => notifier.refresh(),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = notifications[index];
          return _buildNotificationCard(context, ref, notifier, item, isDark);
        },
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    WidgetRef ref,
    NotificationNotifier notifier,
    domain.Notification notification,
    bool isDark,
  ) {
    final isUnread = !notification.read;
    final formattedDate = DateFormat('MMM d, h:mm a').format(notification.createdAt);

    return Card(
      key: Key('notification_item_${notification.id}'),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isUnread
              ? AppTheme.primary.withValues(alpha: 0.5)
              : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          width: isUnread ? 1.5 : 1,
        ),
      ),
      color: isUnread
          ? AppTheme.primary.withValues(alpha: isDark ? 0.12 : 0.06)
          : (isDark ? AppTheme.darkSurface : AppTheme.lightSurface),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _handleNotificationTap(context, ref, notifier, notification),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon with badge
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (isUnread ? AppTheme.primary : AppTheme.lightTextMuted)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.assignment_ind_outlined,
                  color: isUnread ? AppTheme.primary : (isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            notification.message,
                            style: TextStyle(
                              fontWeight: isUnread ? FontWeight.w700 : FontWeight.w500,
                              fontSize: 14,
                              color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                            ),
                          ),
                        ),
                        if (isUnread) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formattedDate,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleNotificationTap(
    BuildContext context,
    WidgetRef ref,
    NotificationNotifier notifier,
    domain.Notification notification,
  ) async {
    // 41.06: Mark as read
    await notifier.markAsRead(notification.id);

    if (!context.mounted) return;

    // Search for task across projects
    final session = await ref.read(secureStorageProvider).getSessionMetadata();
    final orgId = session?['org_id'] ?? '';
    final projectRepo = ref.read(projectRepositoryProvider);
    final taskRepo = ref.read(taskRepositoryProvider);

    domain.Task? matchingTask;
    try {
      final projects = await projectRepo.getProjects(orgId);
      for (final project in projects) {
        final tasks = await taskRepo.getTasksByProject(project.id);
        final found = tasks.cast<domain.Task?>().firstWhere(
              (t) => t?.id == notification.taskId,
              orElse: () => null,
            );
        if (found != null) {
          matchingTask = found;
          break;
        }
      }
    } catch (_) {}

    if (!context.mounted) return;

    if (matchingTask != null) {
      context.push('/projects/${matchingTask.projectId}/tasks/${matchingTask.id}');
    } else {
      // 41.07: Missing task handling
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This task is no longer available or has been deleted.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
