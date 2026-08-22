import '../entities/task.dart';
import '../repositories/task_repository.dart';

class AssignTaskUseCase {
  final TaskRepository _repository;

  AssignTaskUseCase(this._repository);

  Future<Task> call(String taskId, String assigneeId) {
    return _repository.assignTask(taskId, assigneeId);
  }
}
