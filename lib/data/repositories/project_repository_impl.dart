import '../../core/errors/app_exception.dart';
import '../../domain/entities/project.dart';
import '../../domain/repositories/project_repository.dart';
import '../datasources/mock_data_source.dart';
import '../models/models.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final MockDataSource _dataSource;

  ProjectRepositoryImpl(this._dataSource);

  @override
  Future<List<Project>> getProjects(String orgId) async {
    final projectModels = await _dataSource.getProjects();
    return projectModels
        .where((p) => p.orgId == orgId)
        .map((p) => p.toDomain())
        .toList();
  }

  @override
  Future<Project> getProjectById(String id) async {
    final projectModels = await _dataSource.getProjects();
    final match = projectModels.cast<ProjectModel?>().firstWhere(
          (p) => p != null && p.id == id,
          orElse: () => null,
        );

    if (match == null) {
      throw NotFoundException(
        message: 'Project with ID $id not found.',
        resourceType: 'Project',
        resourceId: id,
      );
    }
    return match.toDomain();
  }

  @override
  Future<Project> createProject(Project project) async {
    final model = ProjectModel.fromDomain(project);
    final createdModel = await _dataSource.createProject(model);
    return createdModel.toDomain();
  }

  @override
  Future<Project> updateProject(Project project) async {
    final model = ProjectModel.fromDomain(project);
    final updatedModel = await _dataSource.updateProject(model);
    return updatedModel.toDomain();
  }

  @override
  Future<void> deleteProject(String id) async {
    await _dataSource.deleteProject(id);
  }
}
