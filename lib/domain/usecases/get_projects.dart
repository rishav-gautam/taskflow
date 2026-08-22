import '../entities/project.dart';
import '../repositories/project_repository.dart';

class GetProjectsUseCase {
  final ProjectRepository _repository;

  GetProjectsUseCase(this._repository);

  Future<List<Project>> call(String orgId) {
    return _repository.getProjects(orgId);
  }
}
