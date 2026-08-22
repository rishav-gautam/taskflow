import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/domain/entities/entities.dart';

void main() {
  group('Domain Entities Instantiation & Equality', () {
    final now = DateTime.now();

    test('Organization supports properties, copyWith, and equality', () {
      final org1 = Organization(id: 'org_1', name: 'Nimbus', createdAt: now);
      final org2 = Organization(id: 'org_1', name: 'Nimbus', createdAt: now);
      final org3 = org1.copyWith(name: 'Nimbus Digital');

      expect(org1, equals(org2));
      expect(org3.name, equals('Nimbus Digital'));
      expect(org3.id, equals('org_1'));
    });

    test('User supports properties, copyWith, and equality', () {
      const user1 = User(id: 'user_1', name: 'Ava', email: 'ava@nimbus.test', avatarUrl: 'https://avatar/1');
      const user2 = User(id: 'user_1', name: 'Ava', email: 'ava@nimbus.test', avatarUrl: 'https://avatar/1');
      final user3 = user1.copyWith(name: 'Ava T.');

      expect(user1, equals(user2));
      expect(user3.name, equals('Ava T.'));
    });

    test('OrgMember supports properties, copyWith, and equality', () {
      const member1 = OrgMember(orgId: 'org_1', userId: 'user_1', role: UserRole.orgAdmin);
      const member2 = OrgMember(orgId: 'org_1', userId: 'user_1', role: UserRole.orgAdmin);
      final member3 = member1.copyWith(role: UserRole.member);

      expect(member1, equals(member2));
      expect(member3.role, equals(UserRole.member));
    });

    test('Project supports properties, copyWith, and equality', () {
      final project1 = Project(
        id: 'proj_1',
        orgId: 'org_1',
        name: 'Site Redesign',
        description: 'Rebuild site',
        taskCount: 5,
        status: ProjectStatus.active,
        createdAt: now,
      );
      final project2 = Project(
        id: 'proj_1',
        orgId: 'org_1',
        name: 'Site Redesign',
        description: 'Rebuild site',
        taskCount: 5,
        status: ProjectStatus.active,
        createdAt: now,
      );
      final project3 = project1.copyWith(status: ProjectStatus.completed, taskCount: 0);

      expect(project1, equals(project2));
      expect(project3.status, equals(ProjectStatus.completed));
      expect(project3.taskCount, equals(0));
    });

    test('Task supports properties, copyWith, clearing assignee, and equality', () {
      final task1 = Task(
        id: 'task_1',
        projectId: 'proj_1',
        title: 'Draft wireframes',
        description: 'Wireframes layout',
        status: TaskStatus.inProgress,
        priority: TaskPriority.high,
        assigneeId: 'user_2',
        dueDate: now,
        createdAt: now,
      );
      final task2 = Task(
        id: 'task_1',
        projectId: 'proj_1',
        title: 'Draft wireframes',
        description: 'Wireframes layout',
        status: TaskStatus.inProgress,
        priority: TaskPriority.high,
        assigneeId: 'user_2',
        dueDate: now,
        createdAt: now,
      );
      final task3 = task1.copyWith(clearAssignee: true);
      final task4 = task1.copyWith(status: TaskStatus.done);

      expect(task1, equals(task2));
      expect(task3.assigneeId, isNull);
      expect(task4.status, equals(TaskStatus.done));
    });

    test('Comment supports properties, copyWith, and equality', () {
      final comment1 = Comment(
        id: 'cmt_1',
        taskId: 'task_1',
        userId: 'user_2',
        content: 'Looks good',
        createdAt: now,
      );
      final comment2 = Comment(
        id: 'cmt_1',
        taskId: 'task_1',
        userId: 'user_2',
        content: 'Looks good',
        createdAt: now,
      );
      final comment3 = comment1.copyWith(content: 'Looks great!');

      expect(comment1, equals(comment2));
      expect(comment3.content, equals('Looks great!'));
    });

    test('Notification supports properties, copyWith, and equality', () {
      final notif1 = Notification(
        id: 'notif_1',
        userId: 'user_1',
        taskId: 'task_1',
        message: 'Assigned to wireframes',
        read: false,
        createdAt: now,
      );
      final notif2 = Notification(
        id: 'notif_1',
        userId: 'user_1',
        taskId: 'task_1',
        message: 'Assigned to wireframes',
        read: false,
        createdAt: now,
      );
      final notif3 = notif1.copyWith(read: true);

      expect(notif1, equals(notif2));
      expect(notif3.read, isTrue);
    });
  });
}
