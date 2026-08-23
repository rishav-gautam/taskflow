import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local_cache_data_source.dart';
import '../../data/datasources/mock_data_source.dart';
import '../../data/datasources/secure_storage.dart';
import '../utils/clock.dart';
import '../auth/authorization_service.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../data/repositories/project_repository_impl.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/repositories.dart';
import '../../domain/usecases/usecases.dart';
import '../../features/auth/state/auth_notifier.dart';
import '../../features/auth/state/auth_state.dart';
import '../../features/projects/state/create_project_controller.dart';
import '../../features/projects/state/create_project_state.dart';
import '../../features/projects/state/edit_project_controller.dart';
import '../../features/projects/state/edit_project_state.dart';
import '../../features/projects/state/project_list_state.dart';
import '../../features/projects/state/project_notifier.dart';

final mockDataSourceProvider = Provider<MockDataSource>((ref) {
  return MockDataSourceImpl();
});

final cacheDataSourceProvider = Provider<LocalCacheDataSource>((ref) {
  return LocalCacheDataSourceImpl();
});

final secureStorageProvider = Provider<SecureStorage>((ref) {
  return SecureStorageImpl();
});

final authorizationServiceProvider = Provider<AuthorizationService>((ref) {
  return AuthorizationService(ref.watch(secureStorageProvider));
});

final clockProvider = Provider<Clock>((ref) {
  return const SystemClock();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dataSource = ref.watch(mockDataSourceProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  final clock = ref.watch(clockProvider);
  return AuthRepositoryImpl(dataSource, secureStorage, clock);
});

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  final dataSource = ref.watch(mockDataSourceProvider);
  final authRepository = ref.watch(authRepositoryProvider);
  final cache = ref.watch(cacheDataSourceProvider);
  return ProjectRepositoryImpl(dataSource, authRepository, cache);
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final dataSource = ref.watch(mockDataSourceProvider);
  final authRepository = ref.watch(authRepositoryProvider);
  final cache = ref.watch(cacheDataSourceProvider);
  return TaskRepositoryImpl(dataSource, authRepository, cache);
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final dataSource = ref.watch(mockDataSourceProvider);
  final authRepository = ref.watch(authRepositoryProvider);
  return UserRepositoryImpl(dataSource, authRepository);
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final dataSource = ref.watch(mockDataSourceProvider);
  final authRepository = ref.watch(authRepositoryProvider);
  return NotificationRepositoryImpl(dataSource, authRepository);
});

// Usecases Providers
final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  return LogoutUseCase(ref.watch(authRepositoryProvider));
});

final checkSessionUseCaseProvider = Provider<CheckSessionUseCase>((ref) {
  return CheckSessionUseCase(ref.watch(authRepositoryProvider));
});

final refreshTokenUseCaseProvider = Provider<RefreshTokenUseCase>((ref) {
  return RefreshTokenUseCase(ref.watch(authRepositoryProvider));
});

final getProjectsUseCaseProvider = Provider<GetProjectsUseCase>((ref) {
  return GetProjectsUseCase(ref.watch(projectRepositoryProvider));
});

final getProjectUseCaseProvider = Provider<GetProjectUseCase>((ref) {
  return GetProjectUseCase(ref.watch(projectRepositoryProvider));
});

final createProjectUseCaseProvider = Provider<CreateProjectUseCase>((ref) {
  return CreateProjectUseCase(ref.watch(projectRepositoryProvider));
});

final updateProjectUseCaseProvider = Provider<UpdateProjectUseCase>((ref) {
  return UpdateProjectUseCase(ref.watch(projectRepositoryProvider));
});

final deleteProjectUseCaseProvider = Provider<DeleteProjectUseCase>((ref) {
  return DeleteProjectUseCase(
    ref.watch(projectRepositoryProvider),
    ref.watch(authorizationServiceProvider),
  );
});

final getTasksUseCaseProvider = Provider<GetTasksUseCase>((ref) {
  return GetTasksUseCase(ref.watch(taskRepositoryProvider));
});

final getTaskUseCaseProvider = Provider<GetTaskUseCase>((ref) {
  return GetTaskUseCase(ref.watch(taskRepositoryProvider));
});

final createTaskUseCaseProvider = Provider<CreateTaskUseCase>((ref) {
  return CreateTaskUseCase(ref.watch(taskRepositoryProvider));
});

final updateTaskUseCaseProvider = Provider<UpdateTaskUseCase>((ref) {
  return UpdateTaskUseCase(ref.watch(taskRepositoryProvider));
});

final deleteTaskUseCaseProvider = Provider<DeleteTaskUseCase>((ref) {
  return DeleteTaskUseCase(ref.watch(taskRepositoryProvider));
});

final assignTaskUseCaseProvider = Provider<AssignTaskUseCase>((ref) {
  return AssignTaskUseCase(
    ref.watch(taskRepositoryProvider),
    ref.watch(projectRepositoryProvider),
    ref.watch(userRepositoryProvider),
    ref.watch(authorizationServiceProvider),
  );
});

final unassignTaskUseCaseProvider = Provider<UnassignTaskUseCase>((ref) {
  return UnassignTaskUseCase(ref.watch(taskRepositoryProvider));
});

final getOrganizationMembersUseCaseProvider = Provider<GetOrganizationMembersUseCase>((ref) {
  return GetOrganizationMembersUseCase(ref.watch(userRepositoryProvider));
});

final organizationMembersProvider = FutureProvider.family<List<User>, String>((ref, orgId) async {
  return ref.watch(getOrganizationMembersUseCaseProvider)(orgId);
});


// Auth Notifier Provider
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    loginUseCase: ref.watch(loginUseCaseProvider),
    logoutUseCase: ref.watch(logoutUseCaseProvider),
    checkSessionUseCase: ref.watch(checkSessionUseCaseProvider),
    userRepository: ref.watch(userRepositoryProvider),
    secureStorage: ref.watch(secureStorageProvider),
  );
});

// Create Project Controller — transient form controller (auto-disposed so each
// visit to the create screen starts from a fresh idle state).
final createProjectControllerProvider = StateNotifierProvider.autoDispose<
    CreateProjectController, CreateProjectState>((ref) {
  return CreateProjectController(
    createProjectUseCase: ref.watch(createProjectUseCaseProvider),
    clock: ref.watch(clockProvider),
  );
});

// Edit Project Controller — transient form controller (auto-disposed so each
// visit to the edit screen starts from a fresh idle state).
final editProjectControllerProvider = StateNotifierProvider.autoDispose<
    EditProjectController, EditProjectState>((ref) {
  return EditProjectController(
    updateProjectUseCase: ref.watch(updateProjectUseCaseProvider),
  );
});

// Project Notifier Provider — scoped per organization via family.
// Usage: ref.watch(projectNotifierProvider('org_1'))
final projectNotifierProvider =
    StateNotifierProvider.family<ProjectNotifier, ProjectListState, String>(
  (ref, orgId) {
    return ProjectNotifier(
      getProjectsUseCase: ref.watch(getProjectsUseCaseProvider),
      createProjectUseCase: ref.watch(createProjectUseCaseProvider),
      updateProjectUseCase: ref.watch(updateProjectUseCaseProvider),
      deleteProjectUseCase: ref.watch(deleteProjectUseCaseProvider),
      orgId: orgId,
    );
  },
);

// Task Details Provider family
final taskDetailsProvider = FutureProvider.family<Task, String>((ref, taskId) async {
  return ref.watch(getTaskUseCaseProvider)(taskId);
});

// Task Comments Provider family
final taskCommentsProvider = FutureProvider.family<List<Comment>, String>((ref, taskId) async {
  return ref.watch(taskRepositoryProvider).getCommentsForTask(taskId);
});
