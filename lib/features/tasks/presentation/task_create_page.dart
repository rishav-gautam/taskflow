import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/di/providers.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/utils/enum_ui_extensions.dart';
import '../../../domain/entities/entities.dart';
import '../state/task_notifier.dart';

final _projectDetailsProvider = FutureProvider.family<Project, String>((ref, projectId) async {
  return ref.watch(getProjectUseCaseProvider)(projectId);
});

/// 33.02 — TaskCreatePage allows users to input details and create a new task.
class TaskCreatePage extends ConsumerStatefulWidget {
  const TaskCreatePage({
    super.key,
    required this.projectId,
  });

  final String projectId;

  @override
  ConsumerState<TaskCreatePage> createState() => _TaskCreatePageState();
}

class _TaskCreatePageState extends ConsumerState<TaskCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  TaskStatus _status = TaskStatus.todo;
  TaskPriority _priority = TaskPriority.medium;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));
  String? _assigneeId;

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDueDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final now = DateTime.now();
      final id = 't_${now.microsecondsSinceEpoch}';
      
      final newTask = Task(
        id: id,
        projectId: widget.projectId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        status: _status,
        priority: _priority,
        dueDate: _dueDate,
        assigneeId: _assigneeId,
        createdAt: now,
      );

      await ref.read(taskNotifierProvider(widget.projectId).notifier).createTask(newTask);
      
      if (mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/projects/${widget.projectId}/tasks');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = ErrorMapper.mapToUserMessage(e);
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final projectAsync = ref.watch(_projectDetailsProvider(widget.projectId));

    // Handle initial project load
    if (projectAsync.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (projectAsync.hasError) {
      return Scaffold(
        appBar: AppBar(title: const Text('Create Task')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                const SizedBox(height: 16),
                Text(
                  'Failed to load project details.',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  ErrorMapper.mapToUserMessage(projectAsync.error!),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final project = projectAsync.value!;
    final membersAsync = ref.watch(organizationMembersProvider(project.orgId));

    // Resolve members list
    final List<User> membersList = [];
    membersAsync.whenData((members) {
      membersList.addAll(members);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Task'),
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
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_errorMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppTheme.spacingMd),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingMd),
                  ],

                  // 33.03 — Title Field
                  _buildLabel('Title'),
                  const SizedBox(height: AppTheme.spacingSm),
                  TextFormField(
                    key: const Key('title_field'),
                    controller: _titleController,
                    decoration: InputDecoration(
                      hintText: 'Task Title',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Title is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // 33.04 — Description Field
                  _buildLabel('Description'),
                  const SizedBox(height: AppTheme.spacingSm),
                  TextFormField(
                    key: const Key('description_field'),
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Task Description (optional)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // 33.05 — Status Dropdown
                  _buildLabel('Status'),
                  const SizedBox(height: AppTheme.spacingSm),
                  DropdownButtonFormField<TaskStatus>(
                    key: const Key('status_dropdown'),
                    initialValue: _status,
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
                      if (val != null) {
                        setState(() => _status = val);
                      }
                    },
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // 33.06 — Priority Dropdown
                  _buildLabel('Priority'),
                  const SizedBox(height: AppTheme.spacingSm),
                  DropdownButtonFormField<TaskPriority>(
                    key: const Key('priority_dropdown'),
                    initialValue: _priority,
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
                      if (val != null) {
                        setState(() => _priority = val);
                      }
                    },
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // 33.08 — Assignee Dropdown
                  _buildLabel('Assignee'),
                  const SizedBox(height: AppTheme.spacingSm),
                  membersAsync.maybeWhen(
                    data: (_) => DropdownButtonFormField<String?>(
                      key: const Key('assignee_dropdown'),
                      initialValue: _assigneeId,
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
                      onChanged: (val) {
                        setState(() => _assigneeId = val);
                      },
                    ),
                    orElse: () => const SizedBox(
                      height: 48,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // 33.07 — Due Date Button
                  _buildLabel('Due Date'),
                  const SizedBox(height: AppTheme.spacingSm),
                  OutlinedButton.icon(
                    key: const Key('due_date_button'),
                    onPressed: () => _selectDueDate(context),
                    icon: const Icon(Icons.calendar_today_rounded, size: 16),
                    label: Text(
                      DateFormat('yyyy-MM-dd').format(_dueDate),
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

                  // 33.09 — Submit Button
                  ElevatedButton(
                    key: const Key('submit_button'),
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary,
                      foregroundColor: isDark ? Colors.white : const Color(0xFF451A03),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Create Task',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                ],
              ),
            ),
          ),
          if (_isSubmitting)
            Container(
              color: Colors.black.withValues(alpha: 0.1),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLabel(String label) {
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
