import '../../core/auth/authorization_service.dart';
import '../repositories/project_repository.dart';

class DeleteProjectUseCase {
  final ProjectRepository _repository;
  final AuthorizationService _authService;

  DeleteProjectUseCase(this._repository, this._authService);

  Future<void> call(String id) async {
    // 1. Fetch project to get its orgId (throws NotFoundException if missing)
    final project = await _repository.getProjectById(id);

    // 2. Perform project deletion authorization checks
    await _authService.checkProjectDelete(project.orgId);

    // 3. Perform cascade project deletion
    await _repository.deleteProject(id);
  }
}
