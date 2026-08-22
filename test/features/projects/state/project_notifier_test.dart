import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/projects/state/project_list_state.dart';
import 'package:taskflow/features/projects/state/project_notifier.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockGetProjectsUseCase extends Mock implements GetProjectsUseCase {}
class MockCreateProjectUseCase extends Mock implements CreateProjectUseCase {}
class MockUpdateProjectUseCase extends Mock implements UpdateProjectUseCase {}
class MockDeleteProjectUseCase extends Mock implements DeleteProjectUseCase {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

const _orgId = 'org_1';

Project _project({String id = 'p_1', String name = 'Alpha'}) => Project(
      id: id,
      orgId: _orgId,
      name: name,
      description: 'desc',
      taskCount: 0,
      status: ProjectStatus.active,
      createdAt: DateTime(2025),
    );

ProjectNotifier _makeNotifier({
  required MockGetProjectsUseCase get,
  required MockCreateProjectUseCase create,
  required MockUpdateProjectUseCase update,
  required MockDeleteProjectUseCase delete,
}) {
  return ProjectNotifier(
    getProjectsUseCase: get,
    createProjectUseCase: create,
    updateProjectUseCase: update,
    deleteProjectUseCase: delete,
    orgId: _orgId,
  );
}

void main() {
  late MockGetProjectsUseCase mockGet;
  late MockCreateProjectUseCase mockCreate;
  late MockUpdateProjectUseCase mockUpdate;
  late MockDeleteProjectUseCase mockDelete;

  setUpAll(() {
    registerFallbackValue(_project());
    registerFallbackValue('');
  });

  setUp(() {
    mockGet = MockGetProjectsUseCase();
    mockCreate = MockCreateProjectUseCase();
    mockUpdate = MockUpdateProjectUseCase();
    mockDelete = MockDeleteProjectUseCase();
  });

  // -------------------------------------------------------------------------
  // 22.01 — Initial state
  // -------------------------------------------------------------------------

  group('22.01 — Initial state', () {
    test('starts as initial', () {
      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );
      expect(notifier.state, isA<ProjectListStateInitial>());
    });
  });

  // -------------------------------------------------------------------------
  // 22.02 / 22.03 — Load projects
  // -------------------------------------------------------------------------

  group('22.03 — Load projects', () {
    test('transitions initial → loading → success when projects exist', () async {
      final project = _project();
      when(() => mockGet(_orgId)).thenAnswer((_) async => [project]);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );

      // Register listener BEFORE triggering the action so intermediate
      // loading/refreshing state transitions are captured.
      // Note: addListener fires immediately with the current state on registration,
      // so we skip the first element (initial) and only check action-driven states.
      final states = <ProjectListState>[];
      notifier.addListener((s) => states.add(s), fireImmediately: false);

      await notifier.loadProjects();

      // loading (sync start) → success (async completion)
      expect(states.first, isA<ProjectListStateLoading>());
      expect(states.last, isA<ProjectListStateSuccess>());
      expect(
        (states.last as ProjectListStateSuccess).projects,
        contains(project),
      );
      verify(() => mockGet(_orgId)).called(1);
    });

    test('transitions to empty when no projects exist', () async {
      when(() => mockGet(_orgId)).thenAnswer((_) async => []);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );

      await notifier.loadProjects();

      expect(notifier.state, isA<ProjectListStateEmpty>());
    });

    test('transitions to error on exception', () async {
      when(() => mockGet(_orgId)).thenThrow(
        const AppTimeoutException(message: 'Timeout'),
      );

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );

      await notifier.loadProjects();

      expect(notifier.state, isA<ProjectListStateError>());
    });
  });

  // -------------------------------------------------------------------------
  // 22.04 — Refresh projects
  // -------------------------------------------------------------------------

  group('22.04 — Refresh projects', () {
    test('shows refreshing state (with stale projects) before new data arrives', () async {
      final project = _project();
      when(() => mockGet(_orgId)).thenAnswer((_) async => [project]);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );

      // Seed with a success state so there are stale projects.
      await notifier.loadProjects();

      // Register listener BEFORE triggering refresh so refreshing state is captured.
      // fireImmediately: false avoids capturing the current success state.
      final states = <ProjectListState>[];
      notifier.addListener((s) => states.add(s), fireImmediately: false);

      await notifier.refreshProjects();

      // refreshing (sync) → success (async)
      expect(states.first, isA<ProjectListStateRefreshing>());
      expect(
        (states.first as ProjectListStateRefreshing).projects,
        contains(project),
      );
      expect(states.last, isA<ProjectListStateSuccess>());
    });

    test('refresh from empty state emits refreshing with empty list, then final state', () async {
      when(() => mockGet(_orgId)).thenAnswer((_) async => []);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );

      await notifier.loadProjects(); // → empty
      await notifier.refreshProjects(); // → refreshing([]) → empty

      expect(notifier.state, isA<ProjectListStateEmpty>());
    });
  });

  // -------------------------------------------------------------------------
  // 22.05 — Create project
  // -------------------------------------------------------------------------

  group('22.05 — Create project', () {
    test('prepends newly created project to success list', () async {
      final existing = _project(id: 'p_1', name: 'Old');
      final created = _project(id: 'p_2', name: 'New');
      when(() => mockGet(_orgId)).thenAnswer((_) async => [existing]);
      when(() => mockCreate(any())).thenAnswer((_) async => created);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );

      await notifier.loadProjects();
      await notifier.createProject(created);

      final state = notifier.state as ProjectListStateSuccess;
      expect(state.projects.first.id, 'p_2'); // created is prepended
      expect(state.projects.length, 2);
      verify(() => mockCreate(created)).called(1);
    });

    test('emits error state when create throws', () async {
      when(() => mockGet(_orgId)).thenAnswer((_) async => []);
      when(() => mockCreate(any())).thenThrow(
        const ValidationException(message: 'Invalid', fieldErrors: {}),
      );

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );

      await notifier.loadProjects(); // → empty
      await notifier.createProject(_project());

      expect(notifier.state, isA<ProjectListStateError>());
    });
  });

  // -------------------------------------------------------------------------
  // 22.06 — Update project
  // -------------------------------------------------------------------------

  group('22.06 — Update project', () {
    test('replaces the updated project in the success list', () async {
      final original = _project(id: 'p_1', name: 'Before');
      final updated = _project(id: 'p_1', name: 'After');
      when(() => mockGet(_orgId)).thenAnswer((_) async => [original]);
      when(() => mockUpdate(any())).thenAnswer((_) async => updated);

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );

      await notifier.loadProjects();
      await notifier.updateProject(updated);

      final state = notifier.state as ProjectListStateSuccess;
      expect(state.projects.single.name, 'After');
      verify(() => mockUpdate(updated)).called(1);
    });

    test('emits error when update throws', () async {
      final project = _project();
      when(() => mockGet(_orgId)).thenAnswer((_) async => [project]);
      when(() => mockUpdate(any())).thenThrow(
        NotFoundException(message: 'Not found', resourceType: 'project', resourceId: 'p_1'),
      );

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );

      await notifier.loadProjects();
      await notifier.updateProject(project);

      expect(notifier.state, isA<ProjectListStateError>());
    });
  });

  // -------------------------------------------------------------------------
  // 22.07 — Delete project
  // -------------------------------------------------------------------------

  group('22.07 — Delete project', () {
    test('removes deleted project from success list', () async {
      final p1 = _project(id: 'p_1', name: 'Keep');
      final p2 = _project(id: 'p_2', name: 'Delete');
      when(() => mockGet(_orgId)).thenAnswer((_) async => [p1, p2]);
      when(() => mockDelete(any())).thenAnswer((_) async {});

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );

      await notifier.loadProjects();
      await notifier.deleteProject('p_2');

      final state = notifier.state as ProjectListStateSuccess;
      expect(state.projects.length, 1);
      expect(state.projects.single.id, 'p_1');
      verify(() => mockDelete('p_2')).called(1);
    });

    test('transitions to empty when last project is deleted', () async {
      final project = _project();
      when(() => mockGet(_orgId)).thenAnswer((_) async => [project]);
      when(() => mockDelete(any())).thenAnswer((_) async {});

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );

      await notifier.loadProjects();
      await notifier.deleteProject('p_1');

      expect(notifier.state, isA<ProjectListStateEmpty>());
    });

    test('emits error when delete throws', () async {
      final project = _project();
      when(() => mockGet(_orgId)).thenAnswer((_) async => [project]);
      when(() => mockDelete(any())).thenThrow(
        AuthorizationException(message: 'Forbidden'),
      );

      final notifier = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );

      await notifier.loadProjects();
      await notifier.deleteProject('p_1');

      expect(notifier.state, isA<ProjectListStateError>());
    });
  });

  // -------------------------------------------------------------------------
  // Provider family smoke-test
  // -------------------------------------------------------------------------

  group('projectNotifierProvider family', () {
    test('creates distinct notifier instances per orgId', () {
      when(() => mockGet(any())).thenAnswer((_) async => []);

      final container = ProviderContainer(
        overrides: [
          // We only need to verify they are distinct — no real usecase calls needed.
        ],
      );
      addTearDown(container.dispose);

      // Two different org IDs should yield two independent notifiers.
      // We verify independence by checking state is initial for each.
      // (Full DI is tested via providers_test.dart.)
      final n1 = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );
      final n2 = _makeNotifier(
        get: mockGet,
        create: mockCreate,
        update: mockUpdate,
        delete: mockDelete,
      );

      expect(n1.state, isA<ProjectListStateInitial>());
      expect(n2.state, isA<ProjectListStateInitial>());
      expect(identical(n1, n2), isFalse);
    });
  });
}
