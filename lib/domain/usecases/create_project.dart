import '../entities/project.dart';
import '../repositories/project_repository.dart';

class CreateProjectUseCase {
  final ProjectRepository _repository;

  CreateProjectUseCase(this._repository);

  Future<Project> call(Project project) {
    return _repository.createProject(project);
  }
}
