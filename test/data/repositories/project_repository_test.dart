import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/datasources/local_cache_data_source.dart';
import 'package:taskflow/data/repositories/project_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/domain/repositories/auth_repository.dart';
import 'package:taskflow/domain/entities/entities.dart';

class MockAuthRepository extends Mock implements AuthRepository {}
class MockLocalCacheDataSource extends Mock implements LocalCacheDataSource {}

void main() {
  late MockDataSourceImpl dataSource;
  late MockAuthRepository mockAuthRepository;
  late ProjectRepositoryImpl projectRepository;
  late MockLocalCacheDataSource mockCache;
  late String rawJson;

  setUpAll(() {
    rawJson = File('mock-data.json').readAsStringSync();
  });

  setUp(() async {
    dataSource = MockDataSourceImpl(
      rawJsonData: rawJson,
      enableDelay: false,
    );
    await dataSource.initialize();
    mockAuthRepository = MockAuthRepository();
    when(() => mockAuthRepository.ensureValidToken()).thenAnswer((_) async => {});
    mockCache = MockLocalCacheDataSource();
    when(() => mockCache.cacheProjects(any(), any())).thenAnswer((_) async {});
    projectRepository = ProjectRepositoryImpl(dataSource, mockAuthRepository, mockCache);
  });

  group('ProjectRepositoryImpl tests', () {
    test('getProjects scopes projects by orgId', () async {
      // Nimbus org_a1b2c3 has 2 projects in mock data
      final nimbusProjects = await projectRepository.getProjects('org_a1b2c3');
      expect(nimbusProjects.length, equals(2));
      expect(nimbusProjects.every((p) => p.orgId == 'org_a1b2c3'), isTrue);

      // Harborlight org_d4e5f6 has 1 project in mock data
      final harborlightProjects = await projectRepository.getProjects('org_d4e5f6');
      expect(harborlightProjects.length, equals(1));
      expect(harborlightProjects.first.id, equals('proj_1003'));
    });

    test('getProjectById returns mapped Project entity or throws NotFoundException', () async {
      final project = await projectRepository.getProjectById('proj_1001');
      expect(project.id, equals('proj_1001'));
      expect(project.name, equals('Website Relaunch'));

      expect(
        () => projectRepository.getProjectById('non_existent'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('project CRUD lifecycle works', () async {
      final newProject = Project(
        id: 'proj_new_repo',
        orgId: 'org_a1b2c3',
        name: 'New Repo Proj',
        description: 'Testing repository CRUD',
        taskCount: 0,
        status: ProjectStatus.active,
        createdAt: DateTime.now(),
      );

      // Create
      final created = await projectRepository.createProject(newProject);
      expect(created.id, equals('proj_new_repo'));

      var list = await projectRepository.getProjects('org_a1b2c3');
      expect(list.length, equals(3));

      // Update
      final updated = created.copyWith(name: 'Updated Repo Name');
      final result = await projectRepository.updateProject(updated);
      expect(result.name, equals('Updated Repo Name'));

      // Delete
      await projectRepository.deleteProject('proj_new_repo');
      list = await projectRepository.getProjects('org_a1b2c3');
      expect(list.length, equals(2));
    });
  });
}
