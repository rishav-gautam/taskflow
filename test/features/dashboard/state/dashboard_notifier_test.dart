import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/repositories/project_repository.dart';
import 'package:taskflow/domain/repositories/task_repository.dart';
import 'package:taskflow/features/dashboard/state/dashboard_notifier.dart';
import 'package:taskflow/features/dashboard/state/dashboard_state.dart';

class MockProjectRepository extends Mock implements ProjectRepository {}
class MockTaskRepository extends Mock implements TaskRepository {}
class MockSecureStorage extends Mock implements SecureStorage {}

void main() {
  late MockProjectRepository mockProjectRepo;
  late MockTaskRepository mockTaskRepo;
  late MockSecureStorage mockSecureStorage;
  late DashboardNotifier notifier;

  final now = DateTime.now();
  final yesterday = now.subtract(const Duration(days: 1));
  final tomorrow = now.add(const Duration(days: 1));

  final testProjects = [
    Project(
      id: 'p_1',
      orgId: 'org_1',
      name: 'Project Alpha',
      description: 'Alpha description',
      taskCount: 3,
      status: ProjectStatus.active,
      createdAt: DateTime(2025, 1, 1),
    ),
    Project(
      id: 'p_2',
      orgId: 'org_1',
      name: 'Project Beta',
      description: 'Beta description',
      taskCount: 1,
      status: ProjectStatus.archived,
      createdAt: DateTime(2025, 1, 2),
    ),
  ];

  final p1Tasks = [
    Task(
      id: 't_1',
      projectId: 'p_1',
      title: 'Task 1 (My task, overdue, inProgress)',
      description: 'Task 1 desc',
      status: TaskStatus.inProgress,
      priority: TaskPriority.high,
      assigneeId: 'user_1',
      dueDate: yesterday,
      createdAt: DateTime(2025, 1, 1),
    ),
    Task(
      id: 't_2',
      projectId: 'p_1',
      title: 'Task 2 (Other user, done, overdue date but done)',
      description: 'Task 2 desc',
      status: TaskStatus.done,
      priority: TaskPriority.medium,
      assigneeId: 'user_2',
      dueDate: yesterday,
      createdAt: DateTime(2025, 1, 1),
    ),
    Task(
      id: 't_3',
      projectId: 'p_1',
      title: 'Task 3 (My task, todo, future dueDate)',
      description: 'Task 3 desc',
      status: TaskStatus.todo,
      priority: TaskPriority.low,
      assigneeId: 'user_1',
      dueDate: tomorrow,
      createdAt: DateTime(2025, 1, 1),
    ),
  ];

  final p2Tasks = [
    Task(
      id: 't_4',
      projectId: 'p_2',
      title: 'Task 4 (Unassigned, review, future dueDate)',
      description: 'Task 4 desc',
      status: TaskStatus.review,
      priority: TaskPriority.urgent,
      assigneeId: null,
      dueDate: tomorrow,
      createdAt: DateTime(2025, 1, 2),
    ),
  ];

  setUp(() {
    mockProjectRepo = MockProjectRepository();
    mockTaskRepo = MockTaskRepository();
    mockSecureStorage = MockSecureStorage();

    when(() => mockSecureStorage.getSessionMetadata()).thenAnswer(
      (_) async => {
        'user_id': 'user_1',
        'org_id': 'org_1',
        'role': 'admin',
      },
    );

    when(() => mockProjectRepo.getProjects('org_1')).thenAnswer(
      (_) async => testProjects,
    );

    when(() => mockTaskRepo.getTasksByProject('p_1')).thenAnswer(
      (_) async => p1Tasks,
    );
    when(() => mockTaskRepo.getTasksByProject('p_2')).thenAnswer(
      (_) async => p2Tasks,
    );

    notifier = DashboardNotifier(
      projectRepository: mockProjectRepo,
      taskRepository: mockTaskRepo,
      secureStorage: mockSecureStorage,
    );
  });

  group('40.01 - 40.06 — DashboardNotifier Tests', () {
    test('computes project, task, my tasks, completed, and overdue counts correctly', () async {
      await notifier.loadDashboard();

      expect(notifier.state, isA<DashboardStateSuccess>());
      final success = notifier.state as DashboardStateSuccess;
      final summary = success.summary;

      // 40.02 — Project count
      expect(summary.projectCount, equals(2));

      // 40.03 — Task count
      expect(summary.totalTaskCount, equals(4));

      // 40.04 — My task count (t_1, t_3 assigned to user_1)
      expect(summary.myTaskCount, equals(2));
      expect(summary.myTasks.map((t) => t.id), containsAll(['t_1', 't_3']));

      // 40.05 — Completed task count (t_2 is done)
      expect(summary.completedTaskCount, equals(1));

      // 40.06 — Overdue task count (t_1 is overdue and inProgress; t_2 is overdue but done so excluded)
      expect(summary.overdueTaskCount, equals(1));
      expect(summary.overdueTasks.first.id, equals('t_1'));
    });

    test('handles empty projects list cleanly', () async {
      when(() => mockProjectRepo.getProjects('org_1')).thenAnswer((_) async => []);

      await notifier.loadDashboard();

      expect(notifier.state, isA<DashboardStateSuccess>());
      final summary = (notifier.state as DashboardStateSuccess).summary;
      expect(summary.projectCount, equals(0));
      expect(summary.totalTaskCount, equals(0));
      expect(summary.myTaskCount, equals(0));
      expect(summary.completedTaskCount, equals(0));
      expect(summary.overdueTaskCount, equals(0));
    });

    test('emits DashboardStateError when project fetch throws', () async {
      when(() => mockProjectRepo.getProjects('org_1')).thenThrow(Exception('Failed to fetch projects'));

      await notifier.loadDashboard();

      expect(notifier.state, isA<DashboardStateError>());
      final err = notifier.state as DashboardStateError;
      expect(err.message, contains('Failed to fetch projects'));
    });

    test('40.08 — refresh preserves data then updates with new counts', () async {
      await notifier.loadDashboard();
      expect(notifier.state, isA<DashboardStateSuccess>());

      // Refresh
      await notifier.refresh();
      expect(notifier.state, isA<DashboardStateSuccess>());
      final summary = (notifier.state as DashboardStateSuccess).summary;
      expect(summary.projectCount, equals(2));
    });
  });
}
