import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/providers.dart';
import '../../../data/datasources/secure_storage.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/repositories/project_repository.dart';
import '../../../domain/repositories/task_repository.dart';
import '../domain/dashboard_summary.dart';
import 'dashboard_state.dart';

class DashboardNotifier extends StateNotifier<DashboardState> {
  final ProjectRepository _projectRepository;
  final TaskRepository _taskRepository;
  final SecureStorage _secureStorage;

  DashboardNotifier({
    required ProjectRepository projectRepository,
    required TaskRepository taskRepository,
    required SecureStorage secureStorage,
  })  : _projectRepository = projectRepository,
        _taskRepository = taskRepository,
        _secureStorage = secureStorage,
        super(const DashboardState.initial());

  Future<void> loadDashboard() async {
    state = const DashboardState.loading();
    await _fetchData();
  }

  Future<void> refresh() async {
    final current = state;
    if (current is DashboardStateSuccess) {
      state = DashboardState.refreshing(current.summary);
    }
    await _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final session = await _secureStorage.getSessionMetadata();
      final orgId = session?['org_id'] ?? '';
      final currentUserId = session?['user_id'] ?? '';

      final projects = await _projectRepository.getProjects(orgId);

      final List<Task> allTasks = [];
      for (final project in projects) {
        final tasks = await _taskRepository.getTasksByProject(project.id);
        allTasks.addAll(tasks);
      }

      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);

      final myTasks = allTasks
          .where((t) => t.assigneeId != null && t.assigneeId == currentUserId)
          .toList();

      final completedTasks =
          allTasks.where((t) => t.status == TaskStatus.done).toList();

      final overdueTasks = allTasks.where((t) {
        if (t.status == TaskStatus.done || t.dueDate == null) return false;
        final dueDay = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
        return dueDay.isBefore(todayStart);
      }).toList();

      final summary = DashboardSummary(
        projectCount: projects.length,
        totalTaskCount: allTasks.length,
        myTaskCount: myTasks.length,
        completedTaskCount: completedTasks.length,
        overdueTaskCount: overdueTasks.length,
        recentProjects: projects,
        myTasks: myTasks,
        overdueTasks: overdueTasks,
      );

      state = DashboardState.success(summary);
    } catch (e) {
      state = DashboardState.error(e.toString());
    }
  }
}

final dashboardNotifierProvider =
    StateNotifierProvider.autoDispose<DashboardNotifier, DashboardState>((ref) {
  final projectRepo = ref.watch(projectRepositoryProvider);
  final taskRepo = ref.watch(taskRepositoryProvider);
  final secureStorage = ref.watch(secureStorageProvider);

  final notifier = DashboardNotifier(
    projectRepository: projectRepo,
    taskRepository: taskRepo,
    secureStorage: secureStorage,
  );
  notifier.loadDashboard();
  return notifier;
});
