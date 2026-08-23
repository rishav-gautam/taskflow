import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/domain/entities/entities.dart';

void main() {
  group('28.08 — TaskFilter Unit Tests', () {
    final t1 = Task(
      id: 't1',
      projectId: 'p1',
      title: 'Task 1',
      description: 'Desc 1',
      status: TaskStatus.todo,
      priority: TaskPriority.low,
      assigneeId: 'u1',
      dueDate: DateTime(2025, 6, 1),
      createdAt: DateTime(2025, 5, 25),
    );

    final t2 = Task(
      id: 't2',
      projectId: 'p1',
      title: 'Task 2',
      description: 'Desc 2',
      status: TaskStatus.inProgress,
      priority: TaskPriority.high,
      assigneeId: 'u2',
      dueDate: DateTime(2025, 6, 5),
      createdAt: DateTime(2025, 5, 25),
    );

    final t3 = Task(
      id: 't3',
      projectId: 'p1',
      title: 'Task 3',
      description: 'Desc 3',
      status: TaskStatus.done,
      priority: TaskPriority.urgent,
      assigneeId: null,
      dueDate: DateTime(2025, 6, 10),
      createdAt: DateTime(2025, 5, 25),
    );

    final allTasks = [t1, t2, t3];

    test('empty filter returns all tasks', () {
      const filter = TaskFilter.empty();
      expect(filter.isEmpty, isTrue);
      expect(filter.isNotEmpty, isFalse);

      final result = filter.apply(allTasks);
      expect(result, equals(allTasks));
    });

    test('28.02 — filters by status', () {
      const filter = TaskFilter(status: TaskStatus.inProgress);
      expect(filter.isEmpty, isFalse);

      final result = filter.apply(allTasks);
      expect(result, equals([t2]));
    });

    test('28.03 — filters by priority', () {
      const filter = TaskFilter(priority: TaskPriority.urgent);
      final result = filter.apply(allTasks);
      expect(result, equals([t3]));
    });

    test('28.04 — filters by assigneeId', () {
      const filter = TaskFilter(assigneeId: 'u1');
      final result = filter.apply(allTasks);
      expect(result, equals([t1]));
    });

    group('28.05 — Date-range logic', () {
      test('filters by dueDateFrom (inclusive)', () {
        // From June 5th onwards
        final filter = TaskFilter(dueDateFrom: DateTime(2025, 6, 5));
        final result = filter.apply(allTasks);
        expect(result, equals([t2, t3]));
      });

      test('filters by dueDateTo (inclusive)', () {
        // Up to June 5th
        final filter = TaskFilter(dueDateTo: DateTime(2025, 6, 5));
        final result = filter.apply(allTasks);
        expect(result, equals([t1, t2]));
      });

      test('filters by range (both from and to inclusive)', () {
        final filter = TaskFilter(
          dueDateFrom: DateTime(2025, 6, 2),
          dueDateTo: DateTime(2025, 6, 7),
        );
        final result = filter.apply(allTasks);
        expect(result, equals([t2]));
      });

      test('ignores time components during date comparisons', () {
        // Task t2 is June 5th. Filter from June 5th 12:00 PM should match June 5th task.
        final filter = TaskFilter(
          dueDateFrom: DateTime(2025, 6, 5, 12, 0),
          dueDateTo: DateTime(2025, 6, 5, 15, 0),
        );
        final result = filter.apply(allTasks);
        expect(result, equals([t2]));
      });
    });

    test('28.06 — combined filters (all criteria matched)', () {
      final filter = TaskFilter(
        status: TaskStatus.inProgress,
        priority: TaskPriority.high,
        assigneeId: 'u2',
        dueDateFrom: DateTime(2025, 6, 1),
        dueDateTo: DateTime(2025, 6, 6),
      );
      final result = filter.apply(allTasks);
      expect(result, equals([t2]));
    });

    test('28.07 — clear filters (copyWith with clear tags)', () {
      final initialFilter = TaskFilter(
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        assigneeId: 'u1',
        dueDateFrom: DateTime(2025, 6, 1),
        dueDateTo: DateTime(2025, 6, 5),
      );

      final cleared = initialFilter.copyWith(
        clearStatus: true,
        clearPriority: true,
        clearAssigneeId: true,
        clearDueDateFrom: true,
        clearDueDateTo: true,
      );

      expect(cleared, equals(const TaskFilter.empty()));
      expect(cleared.isEmpty, isTrue);
    });

    test('copyWith keeps existing values if not specified', () {
      final initialFilter = TaskFilter(
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        assigneeId: 'u1',
        dueDateFrom: DateTime(2025, 6, 1),
        dueDateTo: DateTime(2025, 6, 5),
      );

      final updated = initialFilter.copyWith(
        status: TaskStatus.inProgress,
      );

      expect(updated.status, equals(TaskStatus.inProgress));
      expect(updated.priority, equals(TaskPriority.low));
      expect(updated.assigneeId, equals('u1'));
      expect(updated.dueDateFrom, equals(DateTime(2025, 6, 1)));
      expect(updated.dueDateTo, equals(DateTime(2025, 6, 5)));
    });

    test('supports value equality (Equatable)', () {
      final f1 = TaskFilter(
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        assigneeId: 'u1',
        dueDateFrom: DateTime(2025, 6, 1),
        dueDateTo: DateTime(2025, 6, 5),
      );

      final f2 = TaskFilter(
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        assigneeId: 'u1',
        dueDateFrom: DateTime(2025, 6, 1),
        dueDateTo: DateTime(2025, 6, 5),
      );

      expect(f1, equals(f2));
    });
  });
}
