import '../entities/task.dart';
import '../repositories/task_repository.dart';

class GetTaskUseCase {
  final TaskRepository _repository;

  GetTaskUseCase(this._repository);

  Future<Task> call(String id) {
    return _repository.getTaskById(id);
  }
}
