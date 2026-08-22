import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/models/models.dart';
import 'package:taskflow/debug/mock_scenario.dart';
import 'package:taskflow/debug/mock_scenario_controller.dart';
import 'package:taskflow/domain/entities/enums.dart';

void main() {
  late MockDataSourceImpl dataSource;
  late MockScenarioController scenarioController;
  late String rawJson;

  setUpAll(() {
    // Read the mock JSON file directly from the filesystem
    final file = File('mock-data.json');
    rawJson = file.readAsStringSync();
  });

  setUp(() async {
    scenarioController = MockScenarioController.instance..reset();
    dataSource = MockDataSourceImpl(
      rawJsonData: rawJson,
      enableDelay: false,
      scenarioController: scenarioController,
    );
    await dataSource.initialize();
  });

  group('MockDataSource Initialization & Queries', () {
    test('successfully parses all mock collections', () async {
      final orgs = await dataSource.getOrganizations();
      expect(orgs.length, equals(2));
      expect(orgs.first.name, equals('Nimbus Digital'));

      final users = await dataSource.getUsers();
      expect(users.length, equals(5));

      final members = await dataSource.getOrgMembers();
      expect(members.length, equals(5));
      expect(members.first.role, equals(UserRole.orgAdmin));

      final projects = await dataSource.getProjects();
      expect(projects.length, equals(3));

      final tasks = await dataSource.getTasks();
      expect(tasks.length, equals(15));

      final comments = await dataSource.getComments();
      expect(comments.length, equals(4));

      final notifs = await dataSource.getNotifications();
      expect(notifs.length, equals(3));

      final authResponse = await dataSource.getAuthMockResponse();
      expect(authResponse.accessToken, contains('mock.access.token'));

      final credentials = await dataSource.getTestCredentials();
      expect(credentials.length, equals(4));
    });
  });

  group('MockDataSource Mutations', () {
    test('project lifecycle (create, update, delete)', () async {
      final now = DateTime.now();
      final newProj = ProjectModel(
        id: 'proj_new',
        orgId: 'org_a1b2c3',
        name: 'New project',
        description: 'Description',
        taskCount: 0,
        status: ProjectStatus.active,
        createdAt: now,
      );

      // Create
      await dataSource.createProject(newProj);
      var projects = await dataSource.getProjects();
      expect(projects.length, equals(4));
      expect(projects.any((p) => p.id == 'proj_new'), isTrue);

      // Update
      final updatedProj = newProj.copyWith(name: 'Updated Name');
      await dataSource.updateProject(updatedProj);
      projects = await dataSource.getProjects();
      expect(projects.firstWhere((p) => p.id == 'proj_new').name, equals('Updated Name'));

      // Delete
      await dataSource.deleteProject('proj_new');
      projects = await dataSource.getProjects();
      expect(projects.length, equals(3));
      expect(projects.any((p) => p.id == 'proj_new'), isFalse);
    });

    test('task lifecycle and cascade delete on project removal', () async {
      final now = DateTime.now();
      final newTask = TaskModel(
        id: 'task_new',
        projectId: 'proj_1001',
        title: 'Title',
        description: 'Desc',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        dueDate: now,
        createdAt: now,
      );

      // Create Task
      await dataSource.createTask(newTask);
      var tasks = await dataSource.getTasks();
      expect(tasks.length, equals(16));
      expect(tasks.any((t) => t.id == 'task_new'), isTrue);

      // Update Task
      final updatedTask = newTask.copyWith(status: TaskStatus.inProgress);
      await dataSource.updateTask(updatedTask);
      tasks = await dataSource.getTasks();
      expect(tasks.firstWhere((t) => t.id == 'task_new').status, equals(TaskStatus.inProgress));

      // Cascade Delete
      // Task belongs to proj_1001. Deleting proj_1001 should cascade delete all its tasks.
      final initialTasksCount = (await dataSource.getTasks()).length;
      final projTasksCount = (await dataSource.getTasks()).where((t) => t.projectId == 'proj_1001').length;
      expect(projTasksCount, greaterThan(0));

      await dataSource.deleteProject('proj_1001');
      tasks = await dataSource.getTasks();
      expect(tasks.length, equals(initialTasksCount - projTasksCount));
      expect(tasks.any((t) => t.projectId == 'proj_1001'), isFalse);
    });
  });

  group('MockDataSource Scenario Control Exceptions', () {
    test('throws OfflineException when offline scenario active', () async {
      scenarioController.currentScenario = MockScenario.offline;
      expect(
        () => dataSource.getOrganizations(),
        throwsA(isA<OfflineException>()),
      );
    });

    test('throws NotFoundException when error404 scenario active', () async {
      scenarioController.currentScenario = MockScenario.error404;
      expect(
        () => dataSource.getProjects(),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('throws AppTimeoutException when errorTimeout scenario active', () async {
      scenarioController.currentScenario = MockScenario.errorTimeout;
      expect(
        () => dataSource.getTasks(),
        throwsA(isA<AppTimeoutException>()),
      );
    });

    test('throws ValidationException when errorValidation scenario active', () async {
      scenarioController.currentScenario = MockScenario.errorValidation;
      expect(
        () => dataSource.getUsers(),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
