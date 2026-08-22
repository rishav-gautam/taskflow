import '../entities/project.dart';

abstract interface class ProjectRepository {
  Future<List<Project>> getProjects(String orgId);
  Future<Project> getProjectById(String id);
  Future<Project> createProject(Project project);
  Future<Project> updateProject(Project project);
  Future<void> deleteProject(String id);
}
