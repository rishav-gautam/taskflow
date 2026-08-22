import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/data/models/models.dart';
import 'package:taskflow/domain/entities/entities.dart';

void main() {
  group('JSON Model Serialization / Deserialization & Domain Mapping', () {
    test('OrganizationModel parses and converts to domain', () {
      final jsonMap = {
        'id': 'org_a1b2c3',
        'name': 'Nimbus Digital',
        'created_at': '2025-11-02T09:15:00Z',
      };

      final model = OrganizationModel.fromJson(jsonMap);
      expect(model.id, equals('org_a1b2c3'));
      expect(model.name, equals('Nimbus Digital'));
      expect(model.createdAt, equals(DateTime.parse('2025-11-02T09:15:00Z')));

      final domain = model.toDomain();
      expect(domain.id, equals(model.id));
      expect(domain.name, equals(model.name));

      final backToModel = OrganizationModel.fromDomain(domain);
      expect(backToModel, equals(model));

      final serialized = model.toJson();
      expect(serialized['id'], equals('org_a1b2c3'));
      expect(serialized['created_at'], equals('2025-11-02T09:15:00.000Z'));
    });

    test('UserModel parses and converts to domain', () {
      final jsonMap = {
        'id': 'user_001',
        'name': 'Ava Thompson',
        'email': 'ava.admin@nimbusdigital.test',
        'avatar_url': 'https://i.pravatar.cc/150?img=1',
      };

      final model = UserModel.fromJson(jsonMap);
      expect(model.id, equals('user_001'));
      expect(model.name, equals('Ava Thompson'));
      expect(model.email, equals('ava.admin@nimbusdigital.test'));
      expect(model.avatarUrl, equals('https://i.pravatar.cc/150?img=1'));

      final domain = model.toDomain();
      expect(domain.id, equals(model.id));
      expect(domain.name, equals(model.name));

      final backToModel = UserModel.fromDomain(domain);
      expect(backToModel, equals(model));
    });

    test('OrgMemberModel parses and converts to domain with UserRole support', () {
      final jsonMapAdmin = {
        'org_id': 'org_a1b2c3',
        'user_id': 'user_001',
        'role': 'org_admin',
      };
      final jsonMapMember = {
        'org_id': 'org_a1b2c3',
        'user_id': 'user_002',
        'role': 'member',
      };

      final modelAdmin = OrgMemberModel.fromJson(jsonMapAdmin);
      expect(modelAdmin.role, equals(UserRole.orgAdmin));

      final modelMember = OrgMemberModel.fromJson(jsonMapMember);
      expect(modelMember.role, equals(UserRole.member));

      final domainAdmin = modelAdmin.toDomain();
      expect(domainAdmin.role, equals(UserRole.orgAdmin));
      expect(domainAdmin.userId, equals('user_001'));

      final backToModel = OrgMemberModel.fromDomain(domainAdmin);
      expect(backToModel, equals(modelAdmin));

      expect(modelAdmin.toJson()['role'], equals('org_admin'));
      expect(modelMember.toJson()['role'], equals('member'));
    });

    test('ProjectModel parses and converts to domain with ProjectStatus', () {
      final jsonMap = {
        'id': 'proj_1001',
        'org_id': 'org_a1b2c3',
        'name': 'Website Relaunch',
        'description': 'Redesign rebuild',
        'task_count': 6,
        'status': 'active',
        'created_at': '2025-12-01T10:00:00Z',
      };

      final model = ProjectModel.fromJson(jsonMap);
      expect(model.id, equals('proj_1001'));
      expect(model.status, equals(ProjectStatus.active));
      expect(model.taskCount, equals(6));

      final domain = model.toDomain();
      expect(domain.id, equals(model.id));
      expect(domain.status, equals(ProjectStatus.active));

      final backToModel = ProjectModel.fromDomain(domain);
      expect(backToModel, equals(model));

      expect(model.toJson()['status'], equals('active'));
    });

    test('TaskModel parses and converts to domain with status/priority and date format', () {
      final jsonMap = {
        'id': 'task_2001',
        'project_id': 'proj_1001',
        'title': 'Figma tokens',
        'description': 'spacing typography',
        'status': 'done',
        'priority': 'medium',
        'assignee_id': 'user_002',
        'due_date': '2026-01-05',
        'created_at': '2025-12-02T09:00:00Z',
      };

      final model = TaskModel.fromJson(jsonMap);
      expect(model.id, equals('task_2001'));
      expect(model.status, equals(TaskStatus.done));
      expect(model.priority, equals(TaskPriority.medium));
      expect(model.assigneeId, equals('user_002'));
      expect(model.dueDate, equals(DateTime.parse('2026-01-05')));

      final domain = model.toDomain();
      expect(domain.id, equals(model.id));
      expect(domain.status, equals(TaskStatus.done));
      expect(domain.dueDate, equals(DateTime.parse('2026-01-05')));

      final backToModel = TaskModel.fromDomain(domain);
      expect(backToModel, equals(model));

      final serialized = model.toJson();
      expect(serialized['due_date'], equals('2026-01-05'));
    });

    test('CommentModel parses and converts to domain', () {
      final jsonMap = {
        'id': 'cmt_3001',
        'task_id': 'task_2001',
        'user_id': 'user_001',
        'content': 'Great work',
        'created_at': '2025-12-02T10:00:00Z',
      };

      final model = CommentModel.fromJson(jsonMap);
      expect(model.id, equals('cmt_3001'));
      expect(model.taskId, equals('task_2001'));
      expect(model.userId, equals('user_001'));
      expect(model.content, equals('Great work'));

      final domain = model.toDomain();
      expect(domain.id, equals(model.id));
      expect(domain.content, equals(model.content));

      final backToModel = CommentModel.fromDomain(domain);
      expect(backToModel, equals(model));
    });

    test('NotificationModel parses and converts to domain', () {
      final jsonMap = {
        'id': 'notif_4001',
        'user_id': 'user_002',
        'task_id': 'task_2002',
        'message': 'You have been assigned',
        'read': false,
        'created_at': '2025-12-05T14:45:00Z',
      };

      final model = NotificationModel.fromJson(jsonMap);
      expect(model.id, equals('notif_4001'));
      expect(model.userId, equals('user_002'));
      expect(model.taskId, equals('task_2002'));
      expect(model.read, isFalse);

      final domain = model.toDomain();
      expect(domain.id, equals(model.id));
      expect(domain.read, isFalse);

      final backToModel = NotificationModel.fromDomain(domain);
      expect(backToModel, equals(model));
    });

    test('AuthCredentialModel parses correctly', () {
      final jsonMap = {
        'email': 'ava.admin@nimbusdigital.test',
        'password': 'Password123!',
      };

      final model = AuthCredentialModel.fromJson(jsonMap);
      expect(model.email, equals('ava.admin@nimbusdigital.test'));
      expect(model.password, equals('Password123!'));
    });

    test('AuthResponseModel parses correctly', () {
      final jsonMap = {
        'access_token': 'mock_access',
        'refresh_token': 'mock_refresh',
        'access_token_expires_in_seconds': 900,
        'refresh_token_expires_in_seconds': 604800,
      };

      final model = AuthResponseModel.fromJson(jsonMap);
      expect(model.accessToken, equals('mock_access'));
      expect(model.refreshToken, equals('mock_refresh'));
      expect(model.accessTokenExpiresInSeconds, equals(900));
      expect(model.refreshTokenExpiresInSeconds, equals(604800));
    });
  });
}
