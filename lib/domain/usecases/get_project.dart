import '../entities/project.dart';
import '../repositories/project_repository.dart';

class GetProjectUseCase {
  final ProjectRepository _repository;

  GetProjectUseCase(this._repository);

  Future<Project> call(String id) {
    return _repository.getProjectById(id);
  }
}
