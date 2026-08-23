import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/di/providers.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/utils/enum_ui_extensions.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/entities.dart';
import '../../tasks/state/task_notifier.dart';

/// Local helper providers for fetching project details in task scope
final _projectDetailsProvider = FutureProvider.family<Project, String>((ref, projectId) async {
  return ref.watch(getProjectUseCaseProvider)(projectId);
});

/// 32.02 — TaskDetailsScreen displays complete task details with interactive controls.
class TaskDetailsScreen extends ConsumerStatefulWidget {
  const TaskDetailsScreen({
    super.key,
    required this.projectId,
    required this.taskId,
  });

  final String projectId;
  final String taskId;

  @override
  ConsumerState<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends ConsumerState<TaskDetailsScreen> {
  bool _isUpdating = false;

  Future<void> _updateStatus(Task task, TaskStatus status) async {
    setState(() => _isUpdating = true);
    try {
      final updated = task.copyWith(status: status);
      await ref.read(taskNotifierProvider(widget.projectId).notifier).updateTask(updated);
      ref.invalidate(taskDetailsProvider(widget.taskId));
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _updatePriority(Task task, TaskPriority priority) async {
    setState(() => _isUpdating = true);
    try {
      final updated = task.copyWith(priority: priority);
      await ref.read(taskNotifierProvider(widget.projectId).notifier).updateTask(updated);
      ref.invalidate(taskDetailsProvider(widget.taskId));
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _updateAssignee(Task task, String? assigneeId) async {
    setState(() => _isUpdating = true);
    try {
      if (assigneeId == null) {
        await ref.read(taskNotifierProvider(widget.projectId).notifier).unassignTask(task.id);
      } else {
        await ref.read(taskNotifierProvider(widget.projectId).notifier).assignTask(task.id, assigneeId);
      }
      ref.invalidate(taskDetailsProvider(widget.taskId));
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _selectDueDate(BuildContext context, Task task) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: task.dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _isUpdating = true);
      try {
        final updated = task.copyWith(dueDate: picked);
        await ref.read(taskNotifierProvider(widget.projectId).notifier).updateTask(updated);
        ref.invalidate(taskDetailsProvider(widget.taskId));
      } finally {
        if (mounted) setState(() => _isUpdating = false);
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('confirm_delete_button'),
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    setState(() => _isUpdating = true);
    try {
      await ref.read(taskNotifierProvider(widget.projectId).notifier).deleteTask(task.id);
      if (!context.mounted) return;
      if (context.canPop()) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete task: ${ErrorMapper.mapToUserMessage(e)}'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final taskAsync = ref.watch(taskDetailsProvider(widget.taskId));
    final projectAsync = ref.watch(_projectDetailsProvider(widget.projectId));

    // Handle project & task loading/error states
    if (taskAsync.isLoading || projectAsync.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (taskAsync.hasError || projectAsync.hasError) {
      final errorMsg = taskAsync.hasError
          ? ErrorMapper.mapToUserMessage(taskAsync.error!)
          : ErrorMapper.mapToUserMessage(projectAsync.error!);
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, size: 64, color: Colors.redAccent),
                const SizedBox(height: 16),
                Text(
                  'Task Not Found',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  errorMsg,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/projects/${widget.projectId}/tasks');
                    }
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back to Tasks'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final task = taskAsync.value!;
    final project = projectAsync.value!;
    final membersAsync = ref.watch(organizationMembersProvider(project.orgId));
    final commentsAsync = ref.watch(taskCommentsProvider(widget.taskId));

    // Map members for lookup
    final Map<String, String> membersMap = {};
    final List<User> membersList = [];
    membersAsync.whenData((members) {
      membersList.addAll(members);
      for (final m in members) {
        membersMap[m.id] = m.name;
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/projects/${widget.projectId}/tasks');
            }
          },
        ),
        actions: [
          IconButton(
            key: const Key('edit_task_button'),
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              context.push('/projects/${widget.projectId}/tasks/${widget.taskId}/edit');
            },
          ),
          IconButton(
            key: const Key('delete_task_button'),
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _confirmDelete(context, task),
          ),
        ],
      ),
      body: Stack(
        children: [
          ResponsiveContainer(
            maxWidth: 900,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                // 32.03 — Task Title Card
                Card(
                  elevation: 0,
                  color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    side: BorderSide(
                      color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.name.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          task.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                              ),
                        ),
                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Divider(),
                          const SizedBox(height: 8),
                          Text(
                            task.description,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingLg),

                // 32.04 — Status Selector Dropdown
                _buildFieldLabel('Status'),
                const SizedBox(height: AppTheme.spacingSm),
                DropdownButtonFormField<TaskStatus>(
                  key: const Key('status_dropdown'),
                  initialValue: task.status,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    ),
                  ),
                  dropdownColor: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                  items: TaskStatus.values.map((status) {
                    return DropdownMenuItem<TaskStatus>(
                      value: status,
                      child: Row(
                        children: [
                          Icon(status.icon, color: status.color, size: 18),
                          const SizedBox(width: 8),
                          Text(status.label),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) _updateStatus(task, val);
                  },
                ),
                const SizedBox(height: AppTheme.spacingLg),

                // 32.05 — Priority Selector Dropdown
                _buildFieldLabel('Priority'),
                const SizedBox(height: AppTheme.spacingSm),
                DropdownButtonFormField<TaskPriority>(
                  key: const Key('priority_dropdown'),
                  initialValue: task.priority,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    ),
                  ),
                  dropdownColor: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                  items: TaskPriority.values.map((priority) {
                    return DropdownMenuItem<TaskPriority>(
                      value: priority,
                      child: Row(
                        children: [
                          Icon(priority.icon, color: priority.color, size: 18),
                          const SizedBox(width: 8),
                          Text(priority.label),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) _updatePriority(task, val);
                  },
                ),
                const SizedBox(height: AppTheme.spacingLg),

                // 32.07 — Assignee Selector Dropdown
                _buildFieldLabel('Assignee'),
                const SizedBox(height: AppTheme.spacingSm),
                membersAsync.maybeWhen(
                  data: (_) => DropdownButtonFormField<String?>(
                    key: const Key('assignee_dropdown'),
                    initialValue: task.assigneeId,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                      ),
                    ),
                    dropdownColor: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                    hint: const Text('Unassigned'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Unassigned'),
                      ),
                      ...membersList.map((m) {
                        return DropdownMenuItem<String?>(
                          value: m.id,
                          child: Text(m.name),
                        );
                      }),
                    ],
                    onChanged: (val) => _updateAssignee(task, val),
                  ),
                  orElse: () => const SizedBox(
                    height: 48,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingLg),

                // 32.06 — Due Date Edit Button
                _buildFieldLabel('Due Date'),
                const SizedBox(height: AppTheme.spacingSm),
                OutlinedButton.icon(
                  key: const Key('due_date_button'),
                  onPressed: () => _selectDueDate(context, task),
                  icon: const Icon(Icons.calendar_today_rounded, size: 16),
                  label: Text(
                    DateFormat('yyyy-MM-dd').format(task.dueDate),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    alignment: Alignment.centerLeft,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingXl),

                // 32.08 — Comments Section
                Text(
                  'Comments',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                      ),
                ),
                const SizedBox(height: AppTheme.spacingSm),
                commentsAsync.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (err, stack) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      'Failed to load comments: ${ErrorMapper.mapToUserMessage(err)}',
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                  data: (comments) {
                    if (comments.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: Text(
                          'No comments yet.',
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: comments.length,
                      itemBuilder: (context, index) {
                        final comment = comments[index];
                        final authorName = membersMap[comment.authorId] ?? 'Unknown Author';

                        return Card(
                          margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
                          elevation: 0,
                          color: isDark ? AppTheme.darkSurface.withValues(alpha: 0.5) : Colors.grey[50],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                            side: BorderSide(
                              color: isDark ? Colors.grey[850]! : Colors.grey[200]!,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppTheme.spacingMd),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      authorName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      DateFormat('yyyy-MM-dd HH:mm').format(comment.createdAt),
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: isDark
                                            ? AppTheme.darkTextSecondary
                                            : AppTheme.lightTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  comment.body,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark
                                        ? AppTheme.darkTextPrimary
                                        : AppTheme.lightTextPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
          if (_isUpdating)
            Container(
              color: Colors.black.withValues(alpha: 0.15),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      label,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          ),
    );
  }
}
