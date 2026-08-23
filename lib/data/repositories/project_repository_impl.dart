import '../../core/errors/app_exception.dart';
import '../../domain/entities/project.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/project_repository.dart';
import '../datasources/local_cache_data_source.dart';
import '../datasources/mock_data_source.dart';
import '../models/models.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final MockDataSource _dataSource;
  final AuthRepository _authRepository;
  final LocalCacheDataSource _cache;

  ProjectRepositoryImpl(this._dataSource, this._authRepository, this._cache);

  @override
  Future<List<Project>> getProjects(String orgId) async {
    try {
      await _authRepository.ensureValidToken();
      final projectModels = await _dataSource.getProjects();
      final filtered = projectModels
          .where((p) => p.orgId == orgId)
          .toList();

      // Cache the successful load
      _cache.cacheProjects(orgId, filtered.map((p) => p.toJson()).toList());

      return filtered.map((p) => p.toDomain()).toList();
    } on OfflineException {
      final cached = getCachedProjects(orgId);
      if (cached != null) {
        return cached.data;
      }
      rethrow;
    }
  }

  @override
  Future<Project> getProjectById(String id) async {
    await _authRepository.ensureValidToken();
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
    await _authRepository.ensureValidToken();
    final model = ProjectModel.fromDomain(project);
    final createdModel = await _dataSource.createProject(model);
    return createdModel.toDomain();
  }

  @override
  Future<Project> updateProject(Project project) async {
    await _authRepository.ensureValidToken();
    final model = ProjectModel.fromDomain(project);
    final updatedModel = await _dataSource.updateProject(model);
    return updatedModel.toDomain();
  }

  @override
  Future<void> deleteProject(String id) async {
    await _authRepository.ensureValidToken();
    await _dataSource.deleteProject(id);
  }

  /// Read cached projects for offline fallback.
  CacheEntry<List<Project>>? getCachedProjects(String orgId) {
    final entry = _cache.getCachedProjects(orgId);
    if (entry == null) return null;
    final projects = entry.data
        .map((json) => ProjectModel.fromJson(json).toDomain())
        .toList();
    return CacheEntry(data: projects, cachedAt: entry.cachedAt);
  }
}
