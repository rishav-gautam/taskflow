import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/di/providers.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../domain/entities/entities.dart';
import '../state/task_list_state.dart';
import '../state/task_notifier.dart';
import 'widgets/task_card.dart';
import 'widgets/task_filter_sheet.dart';

/// 30.02 — TaskListPage shows the filtered task list for a specific project.
class TaskListPage extends ConsumerStatefulWidget {
  const TaskListPage({
    super.key,
    required this.projectId,
    this.initialProject,
  });

  final String projectId;
  final Project? initialProject;

  @override
  ConsumerState<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends ConsumerState<TaskListPage> {
  Project? _project;
  bool _projectLoading = true;
  String? _projectError;

  @override
  void initState() {
    super.initState();
    _project = widget.initialProject;
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    if (_project != null) {
      setState(() {
        _projectLoading = false;
        _projectError = null;
      });
      _loadTasksAndMembers();
      return;
    }

    setState(() {
      _projectLoading = true;
      _projectError = null;
    });

    try {
      final project = await ref.read(getProjectUseCaseProvider)(widget.projectId);
      if (mounted) {
        setState(() {
          _project = project;
          _projectLoading = false;
        });
        _loadTasksAndMembers();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _projectLoading = false;
          _projectError = ErrorMapper.mapToUserMessage(e);
        });
      }
    }
  }

  void _loadTasksAndMembers() {
    // Trigger task loading
    ref.read(taskNotifierProvider(widget.projectId).notifier).loadTasks();
  }

  Future<void> _onRefresh() async {
    await ref.read(taskNotifierProvider(widget.projectId).notifier).refreshTasks();
  }

  void _openFilters(BuildContext context, List<User> members, TaskFilter currentFilter) async {
    final newFilter = await showModalBottomSheet<TaskFilter>(
      context: context,
      isScrollControlled: true,
      builder: (context) => TaskFilterSheet(
        initialFilter: currentFilter,
        members: members,
      ),
    );
    if (newFilter != null && mounted) {
      ref.read(taskNotifierProvider(widget.projectId).notifier).setFilter(newFilter);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_projectLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tasks')),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_projectError != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tasks')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _projectError!,
                style: TextStyle(
                  color: isDark ? AppTheme.statusTodo : AppTheme.statusTodo,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _bootstrap,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final project = _project!;
    final taskState = ref.watch(taskNotifierProvider(widget.projectId));
    final membersAsync = ref.watch(organizationMembersProvider(project.orgId));

    // Resolve members map for easy assignee lookup
    final Map<String, String> membersMap = {};
    final List<User> membersList = [];
    membersAsync.whenData((members) {
      membersList.addAll(members);
      for (final m in members) {
        membersMap[m.id] = m.name;
      }
    });

    final currentFilter = switch (taskState) {
      TaskListStateSuccess(:final filter) => filter,
      TaskListStateRefreshing(:final filter) => filter,
      _ => const TaskFilter.empty(),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text('${project.name} Tasks'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          tooltip: 'Back to Projects',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
        actions: [
          // Filter toggle action button with badge indicator when active
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.filter_list_rounded),
                if (currentFilter.isNotEmpty)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 8,
                        minHeight: 8,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              _openFilters(context, membersList, currentFilter);
            },
          ),
        ],
      ),
      body: ResponsiveContainer(
        maxWidth: 1100,
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: membersAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(
                  child: Text('Failed to load organization members: ${ErrorMapper.mapToUserMessage(err)}'),
                ),
                data: (_) {
                  return switch (taskState) {
                    TaskListStateInitial() || TaskListStateLoading() => const Center(
                        child: CircularProgressIndicator(),
                      ),
                    TaskListStateError(:final message) => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Failed to load tasks', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            Text(message, style: TextStyle(color: Colors.red[400])),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadTasksAndMembers,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    TaskListStateEmpty() => const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.assignment_outlined, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('No tasks yet'),
                            SizedBox(height: 8),
                            Text('Create your first task using the button below'),
                          ],
                        ),
                      ),
                    TaskListStateSuccess(:final tasks, :final filter) => Column(
                        children: [
                          _buildActiveFiltersBar(context, filter, membersMap),
                          Expanded(
                            child: _buildTaskListContent(context, tasks, filter, membersMap),
                          ),
                        ],
                      ),
                    TaskListStateRefreshing(:final tasks, :final filter) => Column(
                        children: [
                          const LinearProgressIndicator(),
                          _buildActiveFiltersBar(context, filter, membersMap),
                          Expanded(
                            child: _buildTaskListContent(context, tasks, filter, membersMap),
                          ),
                        ],
                      ),
                  };
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('add_task_fab'),
        onPressed: () {
          context.push('/projects/${widget.projectId}/tasks/new');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildActiveFiltersBar(BuildContext context, TaskFilter filter, Map<String, String> membersMap) {
    if (filter.isEmpty) return const SizedBox.shrink();

    final List<Widget> filterChips = [];

    if (filter.status != null) {
      filterChips.add(
        InputChip(
          label: Text('Status: ${filter.status!.name.toUpperCase()}'),
          onDeleted: () {
            ref.read(taskNotifierProvider(widget.projectId).notifier).setFilter(
              filter.copyWith(clearStatus: true),
            );
          },
        ),
      );
    }

    if (filter.priority != null) {
      filterChips.add(
        InputChip(
          label: Text('Priority: ${filter.priority!.name.toUpperCase()}'),
          onDeleted: () {
            ref.read(taskNotifierProvider(widget.projectId).notifier).setFilter(
              filter.copyWith(clearPriority: true),
            );
          },
        ),
      );
    }

    if (filter.assigneeId != null) {
      final name = membersMap[filter.assigneeId] ?? 'Unknown';
      filterChips.add(
        InputChip(
          label: Text('Assignee: $name'),
          onDeleted: () {
            ref.read(taskNotifierProvider(widget.projectId).notifier).setFilter(
              filter.copyWith(clearAssigneeId: true),
            );
          },
        ),
      );
    }

    if (filter.dueDateFrom != null || filter.dueDateTo != null) {
      String label = 'Due: ';
      if (filter.dueDateFrom != null) {
        label += 'from ${DateFormat('MM-dd').format(filter.dueDateFrom!)} ';
      }
      if (filter.dueDateTo != null) {
        label += 'to ${DateFormat('MM-dd').format(filter.dueDateTo!)}';
      }
      filterChips.add(
        InputChip(
          label: Text(label),
          onDeleted: () {
            ref.read(taskNotifierProvider(widget.projectId).notifier).setFilter(
              filter.copyWith(clearDueDateFrom: true, clearDueDateTo: true),
            );
          },
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd, vertical: 4),
      child: Row(
        children: filterChips.map((chip) => Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: chip,
        )).toList(),
      ),
    );
  }

  Widget _buildTaskListContent(
    BuildContext context,
    List<Task> tasks,
    TaskFilter filter,
    Map<String, String> membersMap,
  ) {
    final filteredTasks = filter.apply(tasks);

    if (filteredTasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off_rounded, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('No tasks match your filters'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.read(taskNotifierProvider(widget.projectId).notifier).clearFilter();
              },
              child: const Text('Clear Filters'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: Responsive.isWide(context)
          ? GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd, vertical: AppTheme.spacingSm),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: Responsive.gridCrossAxisCount(context, mobile: 1, tablet: 2, desktop: 2),
                mainAxisExtent: 180,
                crossAxisSpacing: AppTheme.spacingMd,
                mainAxisSpacing: AppTheme.spacingSm,
              ),
              itemCount: filteredTasks.length,
              itemBuilder: (context, index) {
                final task = filteredTasks[index];
                final assigneeName = task.assigneeId != null ? membersMap[task.assigneeId] : null;

                return TaskCard(
                  key: ValueKey(task.id),
                  task: task,
                  assigneeName: assigneeName,
                  onTap: () {
                    context.push('/projects/${widget.projectId}/tasks/${task.id}');
                  },
                );
              },
            )
          : ListView.builder(
              itemCount: filteredTasks.length,
              itemBuilder: (context, index) {
                final task = filteredTasks[index];
                final assigneeName = task.assigneeId != null ? membersMap[task.assigneeId] : null;

                return TaskCard(
                  key: ValueKey(task.id),
                  task: task,
                  assigneeName: assigneeName,
                  onTap: () {
                    context.push('/projects/${widget.projectId}/tasks/${task.id}');
                  },
                );
              },
            ),
    );
  }
}

