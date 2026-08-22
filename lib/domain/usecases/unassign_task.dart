import '../entities/task.dart';
import '../repositories/task_repository.dart';

class UnassignTaskUseCase {
  final TaskRepository _repository;

  UnassignTaskUseCase(this._repository);

  Future<Task> call(String taskId) {
    return _repository.unassignTask(taskId);
  }
}
