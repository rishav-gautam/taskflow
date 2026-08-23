import 'dart:convert';
import 'package:flutter/services.dart';
import '../../core/errors/app_exception.dart';
import '../../debug/mock_scenario.dart';
import '../../debug/mock_scenario_controller.dart';
import '../models/models.dart';

abstract interface class MockDataSource {
  Future<void> initialize();
  Future<List<OrganizationModel>> getOrganizations();
  Future<List<UserModel>> getUsers();
  Future<List<OrgMemberModel>> getOrgMembers();
  Future<List<ProjectModel>> getProjects();
  Future<List<TaskModel>> getTasks();
  Future<List<CommentModel>> getComments();
  Future<List<NotificationModel>> getNotifications();
  Future<AuthResponseModel> getAuthMockResponse();
  Future<List<Map<String, dynamic>>> getTestCredentials();

  // Mutations (In-Memory Store)
  Future<ProjectModel> createProject(ProjectModel project);
  Future<ProjectModel> updateProject(ProjectModel project);
  Future<void> deleteProject(String projectId);
  Future<TaskModel> createTask(TaskModel task);
  Future<TaskModel> updateTask(TaskModel task);
  Future<void> deleteTask(String taskId);
  Future<NotificationModel> markNotificationAsRead(String id);
  Future<void> markAllNotificationsAsRead(String userId);
  Future<void> reset();
}

class MockDataSourceImpl implements MockDataSource {
  final AssetBundle? _assetBundle;
  final String? _rawJsonData;
  final bool _enableDelay;
  final MockScenarioController _scenarioController;

  bool _initialized = false;

  // In-Memory mutable collections
  late List<OrganizationModel> _organizations;
  late List<UserModel> _users;
  late List<OrgMemberModel> _orgMembers;
  late List<ProjectModel> _projects;
  late List<TaskModel> _tasks;
  late List<CommentModel> _comments;
  late List<NotificationModel> _notifications;
  late AuthResponseModel _authMockResponse;
  late List<Map<String, dynamic>> _testCredentials;

  MockDataSourceImpl({
    AssetBundle? assetBundle,
    String? rawJsonData,
    bool enableDelay = true,
    MockScenarioController? scenarioController,
  })  : _assetBundle = assetBundle,
        _rawJsonData = rawJsonData,
        _enableDelay = enableDelay,
        _scenarioController = scenarioController ?? MockScenarioController.instance;

  @override
  Future<void> reset() async {
    _initialized = false;
    await initialize();
  }

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      final rawData = _rawJsonData;
      final String jsonStr;
      if (rawData != null) {
        jsonStr = rawData;
      } else {
        final bundle = _assetBundle ?? rootBundle;
        jsonStr = await bundle.loadString('assets/data/mock-data.json');
      }

      final Map<String, dynamic> data = json.decode(jsonStr) as Map<String, dynamic>;

      _organizations = (data['organizations'] as List<dynamic>)
          .map((e) => OrganizationModel.fromJson(e as Map<String, dynamic>))
          .toList();

      _users = (data['users'] as List<dynamic>)
          .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
          .toList();

      _orgMembers = (data['org_members'] as List<dynamic>)
          .map((e) => OrgMemberModel.fromJson(e as Map<String, dynamic>))
          .toList();

      _projects = (data['projects'] as List<dynamic>)
          .map((e) => ProjectModel.fromJson(e as Map<String, dynamic>))
          .toList();

      _tasks = (data['tasks'] as List<dynamic>)
          .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
          .toList();

      _comments = (data['comments'] as List<dynamic>)
          .map((e) => CommentModel.fromJson(e as Map<String, dynamic>))
          .toList();

      _notifications = (data['notifications'] as List<dynamic>)
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final authMock = data['auth_mock'] as Map<String, dynamic>;
      _authMockResponse = AuthResponseModel.fromJson(
          authMock['mock_login_response'] as Map<String, dynamic>);

      _testCredentials = (authMock['test_credentials'] as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      _initialized = true;
    } catch (e) {
      throw UnknownAppException(
        message: 'Failed to load or parse mock data source: $e',
      );
    }
  }

  Future<void> _checkScenarioAndDelay() async {
    if (!_initialized) {
      await initialize();
    }

    // Apply simulated delay if enabled
    if (_enableDelay) {
      // Configurable 300-800ms delay
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }

    // Read active debug scenario
    switch (_scenarioController.currentScenario) {
      case MockScenario.normal:
        break;
      case MockScenario.offline:
        throw const OfflineException(message: 'No internet connection.');
      case MockScenario.error404:
        throw const NotFoundException(message: 'The requested resource was not found.');
      case MockScenario.errorTimeout:
        throw const AppTimeoutException(message: 'Request timed out.');
      case MockScenario.errorValidation:
        throw const ValidationException(
          message: 'Validation failed',
          fieldErrors: {'field': 'Invalid input data supplied'},
        );
    }
  }

  @override
  Future<List<OrganizationModel>> getOrganizations() async {
    await _checkScenarioAndDelay();
    return List.unmodifiable(_organizations);
  }

  @override
  Future<List<UserModel>> getUsers() async {
    await _checkScenarioAndDelay();
    return List.unmodifiable(_users);
  }

  @override
  Future<List<OrgMemberModel>> getOrgMembers() async {
    await _checkScenarioAndDelay();
    return List.unmodifiable(_orgMembers);
  }

  @override
  Future<List<ProjectModel>> getProjects() async {
    await _checkScenarioAndDelay();
    return List.unmodifiable(_projects);
  }

  @override
  Future<List<TaskModel>> getTasks() async {
    await _checkScenarioAndDelay();
    return List.unmodifiable(_tasks);
  }

  @override
  Future<List<CommentModel>> getComments() async {
    await _checkScenarioAndDelay();
    return List.unmodifiable(_comments);
  }

  @override
  Future<List<NotificationModel>> getNotifications() async {
    await _checkScenarioAndDelay();
    return List.unmodifiable(_notifications);
  }

  @override
  Future<AuthResponseModel> getAuthMockResponse() async {
    await _checkScenarioAndDelay();
    return _authMockResponse;
  }

  @override
  Future<List<Map<String, dynamic>>> getTestCredentials() async {
    await _checkScenarioAndDelay();
    return _testCredentials;
  }

  // In-Memory Mutations
  @override
  Future<ProjectModel> createProject(ProjectModel project) async {
    await _checkScenarioAndDelay();
    if (_projects.any((p) => p.id == project.id)) {
      throw const ValidationException(message: 'Project ID already exists.');
    }
    _projects.add(project);
    return project;
  }

  @override
  Future<ProjectModel> updateProject(ProjectModel project) async {
    await _checkScenarioAndDelay();
    final index = _projects.indexWhere((p) => p.id == project.id);
    if (index == -1) {
      throw const NotFoundException(message: 'Project not found.');
    }
    _projects[index] = project;
    return project;
  }

  @override
  Future<void> deleteProject(String projectId) async {
    await _checkScenarioAndDelay();
    final index = _projects.indexWhere((p) => p.id == projectId);
    if (index == -1) {
      throw const NotFoundException(message: 'Project not found.');
    }
    _projects.removeAt(index);
    // Cascade delete project tasks
    _tasks.removeWhere((t) => t.projectId == projectId);
  }

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    await _checkScenarioAndDelay();
    if (_tasks.any((t) => t.id == task.id)) {
      throw const ValidationException(message: 'Task ID already exists.');
    }
    _tasks.add(task);
    return task;
  }

  @override
  Future<TaskModel> updateTask(TaskModel task) async {
    await _checkScenarioAndDelay();
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) {
      throw const NotFoundException(message: 'Task not found.');
    }
    _tasks[index] = task;
    return task;
  }

  @override
  Future<void> deleteTask(String taskId) async {
    await _checkScenarioAndDelay();
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) {
      throw const NotFoundException(message: 'Task not found.');
    }
    _tasks.removeAt(index);
  }

  @override
  Future<NotificationModel> markNotificationAsRead(String id) async {
    await _checkScenarioAndDelay();
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1) {
      throw const NotFoundException(message: 'Notification not found.');
    }
    final updated = _notifications[index].copyWith(read: true);
    _notifications[index] = updated;
    return updated;
  }

  @override
  Future<void> markAllNotificationsAsRead(String userId) async {
    await _checkScenarioAndDelay();
    for (int i = 0; i < _notifications.length; i++) {
      if (_notifications[i].userId == userId) {
        _notifications[i] = _notifications[i].copyWith(read: true);
      }
    }
  }
}
