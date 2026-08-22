import '../../core/errors/app_exception.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/mock_data_source.dart';
import '../models/models.dart';

class TaskRepositoryImpl implements TaskRepository {
  final MockDataSource _dataSource;
  final AuthRepository _authRepository;

  TaskRepositoryImpl(this._dataSource, this._authRepository);

  @override
  Future<List<Task>> getTasksByProject(String projectId) async {
    await _authRepository.ensureValidToken();
    final taskModels = await _dataSource.getTasks();
    return taskModels
        .where((t) => t.projectId == projectId)
        .map((t) => t.toDomain())
        .toList();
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
}
