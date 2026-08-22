import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/utils/enum_ui_extensions.dart';
import 'package:taskflow/domain/entities/enums.dart';

void main() {
  group('TaskStatus Enum Tests', () {
    test('converts correctly from/to JSON', () {
      expect(TaskStatus.fromJson('todo'), equals(TaskStatus.todo));
      expect(TaskStatus.fromJson('in_progress'), equals(TaskStatus.inProgress));
      expect(TaskStatus.fromJson('review'), equals(TaskStatus.review));
      expect(TaskStatus.fromJson('done'), equals(TaskStatus.done));
      expect(TaskStatus.fromJson('IN_PROGRESS'), equals(TaskStatus.inProgress));
      expect(TaskStatus.fromJson(null), equals(TaskStatus.todo));
      expect(TaskStatus.fromJson('invalid_value'), equals(TaskStatus.todo));

      expect(TaskStatus.todo.toJson(), equals('todo'));
      expect(TaskStatus.inProgress.toJson(), equals('in_progress'));
      expect(TaskStatus.review.toJson(), equals('review'));
      expect(TaskStatus.done.toJson(), equals('done'));
    });

    test('provides valid UI colors and icons', () {
      for (final status in TaskStatus.values) {
        expect(status.color, isNotNull);
        expect(status.icon, isNotNull);
        expect(status.label.isNotEmpty, isTrue);
      }
    });
  });

  group('TaskPriority Enum Tests', () {
    test('converts correctly from/to JSON', () {
      expect(TaskPriority.fromJson('low'), equals(TaskPriority.low));
      expect(TaskPriority.fromJson('medium'), equals(TaskPriority.medium));
      expect(TaskPriority.fromJson('high'), equals(TaskPriority.high));
      expect(TaskPriority.fromJson('urgent'), equals(TaskPriority.urgent));
      expect(TaskPriority.fromJson('URGENT'), equals(TaskPriority.urgent));
      expect(TaskPriority.fromJson(null), equals(TaskPriority.medium));
      expect(TaskPriority.fromJson('unknown'), equals(TaskPriority.medium));

      expect(TaskPriority.low.toJson(), equals('low'));
      expect(TaskPriority.medium.toJson(), equals('medium'));
      expect(TaskPriority.high.toJson(), equals('high'));
      expect(TaskPriority.urgent.toJson(), equals('urgent'));
    });

    test('provides valid UI colors and icons', () {
      for (final priority in TaskPriority.values) {
        expect(priority.color, isNotNull);
        expect(priority.icon, isNotNull);
        expect(priority.label.isNotEmpty, isTrue);
      }
    });
  });

  group('UserRole Enum Tests', () {
    test('converts correctly from/to JSON and checks isAdmin', () {
      expect(UserRole.fromJson('org_admin'), equals(UserRole.orgAdmin));
      expect(UserRole.fromJson('member'), equals(UserRole.member));
      expect(UserRole.fromJson(null), equals(UserRole.member));
      expect(UserRole.fromJson('other'), equals(UserRole.member));

      expect(UserRole.orgAdmin.isAdmin, isTrue);
      expect(UserRole.member.isAdmin, isFalse);

      expect(UserRole.orgAdmin.toJson(), equals('org_admin'));
      expect(UserRole.member.toJson(), equals('member'));
    });

    test('provides valid UI colors and icons', () {
      for (final role in UserRole.values) {
        expect(role.color, isNotNull);
        expect(role.icon, isNotNull);
        expect(role.label.isNotEmpty, isTrue);
      }
    });
  });

  group('ProjectStatus Enum Tests', () {
    test('converts correctly from/to JSON', () {
      expect(ProjectStatus.fromJson('active'), equals(ProjectStatus.active));
      expect(ProjectStatus.fromJson('completed'), equals(ProjectStatus.completed));
      expect(ProjectStatus.fromJson('archived'), equals(ProjectStatus.archived));
      expect(ProjectStatus.fromJson(null), equals(ProjectStatus.active));
      expect(ProjectStatus.fromJson('unknown'), equals(ProjectStatus.active));

      expect(ProjectStatus.active.toJson(), equals('active'));
      expect(ProjectStatus.completed.toJson(), equals('completed'));
      expect(ProjectStatus.archived.toJson(), equals('archived'));
    });

    test('provides valid UI colors', () {
      for (final status in ProjectStatus.values) {
        expect(status.color, isNotNull);
        expect(status.label.isNotEmpty, isTrue);
      }
    });
  });
}
