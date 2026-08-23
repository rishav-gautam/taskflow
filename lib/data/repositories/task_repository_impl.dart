import '../../core/errors/app_exception.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/local_cache_data_source.dart';
import '../datasources/mock_data_source.dart';
import '../models/models.dart';

class TaskRepositoryImpl implements TaskRepository {
  final MockDataSource _dataSource;
  final AuthRepository _authRepository;
  final LocalCacheDataSource _cache;

  TaskRepositoryImpl(this._dataSource, this._authRepository, this._cache);

  @override
  Future<List<Task>> getTasksByProject(String projectId) async {
    try {
      await _authRepository.ensureValidToken();
      final taskModels = await _dataSource.getTasks();
      final filtered = taskModels
          .where((t) => t.projectId == projectId)
          .toList();

      // Cache the successful load
      _cache.cacheTasks(projectId, filtered.map((t) => t.toJson()).toList());

      return filtered.map((t) => t.toDomain()).toList();
    } on OfflineException {
      final cached = getCachedTasks(projectId);
      if (cached != null) {
        return cached.data;
      }
      rethrow;
    }
  }

  @override
  Future<Task> getTaskById(String id) async {
    await _authRepository.ensureValidToken();
    final taskModels = await _dataSource.getTasks();
    final match = taskModels.cast<TaskModel?>().firstWhere(
          (t) => t != null && t.id == id,
          orElse: () => null,
        );

    if (match == null) {
      throw NotFoundException(
        message: 'Task with ID $id not found.',
        resourceType: 'Task',
        resourceId: id,
      );
    }
    return match.toDomain();
  }

  @override
  Future<Task> createTask(Task task) async {
    await _authRepository.ensureValidToken();
    final model = TaskModel.fromDomain(task);
    final createdModel = await _dataSource.createTask(model);
    return createdModel.toDomain();
  }

  @override
  Future<Task> updateTask(Task task) async {
    await _authRepository.ensureValidToken();
    final model = TaskModel.fromDomain(task);
    final updatedModel = await _dataSource.updateTask(model);
    return updatedModel.toDomain();
  }

  @override
  Future<void> deleteTask(String id) async {
    await _authRepository.ensureValidToken();
    await _dataSource.deleteTask(id);
  }

  @override
  Future<Task> updateTaskStatus(String taskId, TaskStatus status) async {
    final task = await getTaskById(taskId);
    final updated = task.copyWith(status: status);
    return updateTask(updated);
  }

  @override
  Future<Task> updateTaskPriority(String taskId, TaskPriority priority) async {
    final task = await getTaskById(taskId);
    final updated = task.copyWith(priority: priority);
    return updateTask(updated);
  }

  @override
  Future<Task> assignTask(String taskId, String assigneeId) async {
    final task = await getTaskById(taskId);
    final updated = task.copyWith(assigneeId: assigneeId, clearAssignee: false);
    return updateTask(updated);
  }

  @override
  Future<Task> unassignTask(String taskId) async {
    final task = await getTaskById(taskId);
    final updated = task.copyWith(clearAssignee: true);
    return updateTask(updated);
  }

  @override
  Future<List<Comment>> getCommentsForTask(String taskId) async {
    await _authRepository.ensureValidToken();
    final commentModels = await _dataSource.getComments();
    return commentModels
        .where((c) => c.taskId == taskId)
        .map((c) => c.toDomain())
        .toList();
  }

  /// Read cached tasks for offline fallback.
  CacheEntry<List<Task>>? getCachedTasks(String projectId) {
    final entry = _cache.getCachedTasks(projectId);
    if (entry == null) return null;
    final tasks = entry.data
        .map((json) => TaskModel.fromJson(json).toDomain())
        .toList();
    return CacheEntry(data: tasks, cachedAt: entry.cachedAt);
  }
}
