import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/di/providers.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/entities.dart';
import '../../project/state/project_tasks_notifier.dart';
import '../../project/state/project_tasks_state.dart';
import '../../tasks/presentation/widgets/task_filter_sheet.dart';
import 'widgets/project_header.dart';
import 'widgets/project_task_tile.dart';
import 'widgets/task_summary_strip.dart';

/// 24.01 — Project detail route.
///
/// Displays the project header, derived task summary counts, and the task list
/// with full loading/empty/error states. Admin users also see action buttons.
class ProjectDetailsScreen extends ConsumerStatefulWidget {
  const ProjectDetailsScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<ProjectDetailsScreen> createState() =>
      _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends ConsumerState<ProjectDetailsScreen> {
  Project? _project;
  bool _projectLoading = true;
  String? _projectError;
  bool _isAdmin = false;
  bool _isDeleting = false;
  TaskFilter _filter = const TaskFilter.empty();
  List<User> _members = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  void _openFilterSheet(BuildContext context) async {
    final newFilter = await showModalBottomSheet<TaskFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskFilterSheet(
        initialFilter: _filter,
        members: _members,
      ),
    );

    if (newFilter != null && mounted) {
      setState(() {
        _filter = newFilter;
      });
    }
  }

  Future<void> _bootstrap() async {
    // Load project details.
    try {
      final project =
          await ref.read(getProjectUseCaseProvider).call(widget.id);
      if (mounted) {
        setState(() {
          _project = project;
          _projectLoading = false;
        });

        // Preload members in background for instantaneous filter sheet opening
        ref.read(getOrganizationMembersUseCaseProvider)(project.orgId).then((members) {
          if (mounted) {
            _members = members;
          }
        }).catchError((_) {});
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _projectError = e.toString();
          _projectLoading = false;
        });
      }
    }

    // Check admin status from secure storage.
    try {
      await ref.read(authorizationServiceProvider).checkAdmin();
      if (mounted) setState(() => _isAdmin = true);
    } on Exception catch (_) {
      // Non-admin — _isAdmin stays false.
    }

    // Trigger task load.
    ref
        .read(projectTasksNotifierProvider(widget.id).notifier)
        .loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tasksState = ref.watch(projectTasksNotifierProvider(widget.id));

    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
      floatingActionButton: _projectLoading || _projectError != null
          ? null
          : FloatingActionButton.extended(
              key: const Key('project_details_create_task_fab'),
              backgroundColor: isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary,
              foregroundColor: isDark ? Colors.white : const Color(0xFF451A03),
              onPressed: () async {
                await context.push('/projects/${widget.id}/tasks/new');
                if (mounted) {
                  ref
                      .read(projectTasksNotifierProvider(widget.id).notifier)
                      .loadTasks();
                }
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Task', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
      body: Stack(
        children: [
          _projectLoading
              ? _buildFullPageLoader()
              : _projectError != null
                  ? _buildProjectErrorView(context, isDark)
                  : ResponsiveContainer(
                      maxWidth: 1000,
                      child: _buildContent(context, tasksState, isDark),
                    ),
          if (_isDeleting)
            Container(
              color: Colors.black.withValues(alpha: 0.35),
              child: const Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              ),
            ),
        ],
      ),
    );
  }

  // ── Full-page project loading ──────────────────────────────────────────────

  Widget _buildFullPageLoader() {
    return const Center(
      child: CircularProgressIndicator(color: AppTheme.primary),
    );
  }

  Widget _buildProjectErrorView(BuildContext context, bool isDark) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor:
              isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            },
          ),
          title: const Text('Project'),
        ),
        SliverFillRemaining(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingXl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline_rounded,
                      size: 48, color: AppTheme.error),
                  const SizedBox(height: AppTheme.spacingMd),
                  Text(
                    'Failed to load project',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: isDark
                              ? AppTheme.darkTextPrimary
                              : AppTheme.lightTextPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Main content ──────────────────────────────────────────────────────────

  Widget _buildContent(
    BuildContext context,
    ProjectTasksState tasksState,
    bool isDark,
  ) {
    final project = _project!;

    // Derive task summary counts from loaded tasks (24.03).
    final tasks = tasksState is ProjectTasksStateSuccess
        ? tasksState.tasks
        : const <Task>[];
    final todo = tasks.where((t) => t.status == TaskStatus.todo).length;
    final inProgress =
        tasks.where((t) => t.status == TaskStatus.inProgress).length;
    final review = tasks.where((t) => t.status == TaskStatus.review).length;
    final done = tasks.where((t) => t.status == TaskStatus.done).length;

    return CustomScrollView(
      slivers: [
        // ── 24.02 — Header (SliverAppBar) ─────────────────────────────────
        SliverAppBar(
          expandedHeight: 180,
          pinned: true,
          backgroundColor:
              isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: isDark
                  ? AppTheme.darkTextPrimary
                  : AppTheme.lightTextPrimary,
            ),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            },
          ),
          actions: _isAdmin
              ? [
                  // 24.06 — Admin actions (hidden from non-admins).
                  IconButton(
                    icon: Icon(
                      Icons.edit_outlined,
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.lightTextSecondary,
                    ),
                    tooltip: 'Edit project',
                    onPressed: () => _openEditProject(context, project),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: AppTheme.error,
                    ),
                    tooltip: 'Delete project',
                    onPressed: () =>
                        _confirmDelete(context, project.id, isDark),
                  ),
                ]
              : null,
          flexibleSpace: FlexibleSpaceBar(
            collapseMode: CollapseMode.pin,
            background: ProjectHeader(
              project: project,
              isDark: isDark,
            ),
          ),
        ),

        // ── 24.03 — Task summary counts ────────────────────────────────────
        SliverToBoxAdapter(
          child: TaskSummaryStrip(
            todo: todo,
            inProgress: inProgress,
            review: review,
            done: done,
            isDark: isDark,
          ),
        ),

        // ── 24.04 — Task list / 24.05 — States ────────────────────────────
        _buildTasksSliver(context, tasksState, isDark),

        const SliverToBoxAdapter(
          child: SizedBox(height: AppTheme.spacingXl),
        ),
      ],
    );
  }

  SliverToBoxAdapter _buildTasksSliver(
    BuildContext context,
    ProjectTasksState state,
    bool isDark,
  ) {
    return SliverToBoxAdapter(
      child: switch (state) {
        ProjectTasksStateInitial() || ProjectTasksStateLoading() =>
          _buildTasksLoading(isDark),
        ProjectTasksStateSuccess(:final tasks) =>
          _buildTasksList(context, tasks, isDark),
        ProjectTasksStateEmpty() => _buildTasksEmpty(isDark),
        ProjectTasksStateError(:final message) =>
          _buildTasksError(message, isDark),
      },
    );
  }

  // ── 24.05 — Loading ───────────────────────────────────────────────────────

  Widget _buildTasksLoading(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      child: Center(
        child: Column(
          children: [
            CircularProgressIndicator(
                color: AppTheme.primary, strokeWidth: 2.5),
            const SizedBox(height: AppTheme.spacingMd),
            Text(
              'Loading tasks…',
              style: TextStyle(
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.lightTextSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 24.05 — Empty ─────────────────────────────────────────────────────────

  Widget _buildTasksEmpty(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingXl,
        vertical: AppTheme.spacingXl,
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.checklist_rounded,
                size: 32, color: AppTheme.primary),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Text(
            'No tasks yet',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: isDark
                  ? AppTheme.darkTextPrimary
                  : AppTheme.lightTextPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          Text(
            'Tasks created for this project will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? AppTheme.darkTextSecondary
                  : AppTheme.lightTextSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          OutlinedButton.icon(
            onPressed: () async {
              await context.push('/projects/${widget.id}/tasks/new');
              if (mounted) {
                ref
                    .read(projectTasksNotifierProvider(widget.id).notifier)
                    .loadTasks();
              }
            },
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Create First Task'),
          ),
        ],
      ),
    );
  }

  // ── 24.05 — Error ─────────────────────────────────────────────────────────

  Widget _buildTasksError(String message, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      child: Column(
        children: [
          Icon(Icons.cloud_off_rounded, size: 40, color: AppTheme.error),
          const SizedBox(height: AppTheme.spacingMd),
          Text(
            'Failed to load tasks',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color:
                  isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? AppTheme.darkTextSecondary
                  : AppTheme.lightTextSecondary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),
          OutlinedButton.icon(
            onPressed: () => ref
                .read(projectTasksNotifierProvider(widget.id).notifier)
                .loadTasks(),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Retry'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              side: BorderSide(color: AppTheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  // ── 24.04 — Task list ─────────────────────────────────────────────────────

  Widget _buildTasksList(
      BuildContext context, List<Task> tasks, bool isDark) {
    final filteredTasks = _filter.apply(tasks);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.spacingMd,
            AppTheme.spacingMd,
            AppTheme.spacingMd,
            AppTheme.spacingXs,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _filter.isNotEmpty
                    ? '${filteredTasks.length} of ${tasks.length} ${tasks.length == 1 ? 'task' : 'tasks'}'
                    : '${tasks.length} ${tasks.length == 1 ? 'task' : 'tasks'}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.4,
                  color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_filter.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: TextButton(
                        onPressed: () => setState(() => _filter = const TaskFilter.empty()),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Clear',
                          style: TextStyle(fontSize: 12, color: AppTheme.error, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  TextButton.icon(
                    key: const Key('project_filter_tasks_button'),
                    onPressed: () => _openFilterSheet(context),
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.filter_list_rounded, size: 16),
                        if (_filter.isNotEmpty)
                          Positioned(
                            right: -2,
                            top: -2,
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppTheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    label: Text(
                      _filter.isNotEmpty ? 'Filtered' : 'Filter',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_filter.isNotEmpty) _buildActiveFilterChips(context, isDark),
        if (filteredTasks.isEmpty && tasks.isNotEmpty)
          _buildNoMatchingTasksView(isDark)
        else
          ...filteredTasks.map(
            (task) => ProjectTaskTile(
              key: ValueKey(task.id),
              task: task,
              isDark: isDark,
              onTap: () =>
                  context.push('/projects/${widget.id}/tasks/${task.id}'),
            ),
          ),
      ],
    );
  }

  Widget _buildActiveFilterChips(BuildContext context, bool isDark) {
    final chips = <Widget>[];

    if (_filter.status != null) {
      chips.add(
        Chip(
          label: Text('Status: ${_filter.status!.name.toUpperCase()}', style: const TextStyle(fontSize: 11)),
          deleteIcon: const Icon(Icons.close, size: 14),
          onDeleted: () => setState(() => _filter = _filter.copyWith(clearStatus: true)),
          visualDensity: VisualDensity.compact,
        ),
      );
    }
    if (_filter.priority != null) {
      chips.add(
        Chip(
          label: Text('Priority: ${_filter.priority!.name.toUpperCase()}', style: const TextStyle(fontSize: 11)),
          deleteIcon: const Icon(Icons.close, size: 14),
          onDeleted: () => setState(() => _filter = _filter.copyWith(clearPriority: true)),
          visualDensity: VisualDensity.compact,
        ),
      );
    }
    if (_filter.dueDateFrom != null || _filter.dueDateTo != null) {
      chips.add(
        Chip(
          label: const Text('Due Date Range', style: TextStyle(fontSize: 11)),
          deleteIcon: const Icon(Icons.close, size: 14),
          onDeleted: () => setState(() => _filter = _filter.copyWith(clearDueDateFrom: true, clearDueDateTo: true)),
          visualDensity: VisualDensity.compact,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd, vertical: 4),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: chips,
      ),
    );
  }

  Widget _buildNoMatchingTasksView(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.filter_alt_off_rounded, size: 36, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
            const SizedBox(height: AppTheme.spacingSm),
            Text(
              'No tasks match active filters',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              ),
            ),
            const SizedBox(height: AppTheme.spacingMd),
            OutlinedButton(
              onPressed: () => setState(() => _filter = const TaskFilter.empty()),
              child: const Text('Reset Filter'),
            ),
          ],
        ),
      ),
    );
  }

  // ── 26.02 — Open the edit screen; reload on a confirmed edit ───────────────

  Future<void> _openEditProject(BuildContext context, Project project) async {
    final changed = await context.push<bool>(
      '/projects/${project.id}/edit',
      extra: project,
    );
    if (changed == true) {
      await _reloadProject();
    }
  }

  /// Re-fetches the project so the header reflects an applied edit.
  Future<void> _reloadProject() async {
    try {
      final project = await ref.read(getProjectUseCaseProvider).call(widget.id);
      if (mounted) setState(() => _project = project);
    } on Exception catch (_) {
      // Keep the previously loaded project on a reload failure.
    }
  }

  // ── Admin delete confirmation ──────────────────────────────────────────────

  Future<void> _deleteProject() async {
    final project = _project;
    if (project == null) return;

    setState(() => _isDeleting = true);

    try {
      await ref.read(deleteProjectUseCaseProvider).call(project.id);

      ref.read(projectNotifierProvider(project.orgId).notifier).refreshProjects();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Project "${project.name}" deleted'),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
          ),
        );

      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/');
      }
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _isDeleting = false);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(ErrorMapper.mapToUserMessage(e)),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _confirmDelete(
      BuildContext context, String projectId, bool isDark) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor:
            isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        title: const Text('Delete project?'),
        content: const Text(
          'This will permanently delete the project and all its tasks.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.error,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              _deleteProject();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
