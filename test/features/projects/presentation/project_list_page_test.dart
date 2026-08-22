import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/projects/presentation/project_list_page.dart';
import 'package:taskflow/features/projects/presentation/widgets/project_card.dart';
import 'package:taskflow/features/projects/state/project_list_state.dart';
import 'package:taskflow/features/projects/state/project_notifier.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockGetProjectsUseCase extends Mock implements GetProjectsUseCase {}
class MockCreateProjectUseCase extends Mock implements CreateProjectUseCase {}
class MockUpdateProjectUseCase extends Mock implements UpdateProjectUseCase {}
class MockDeleteProjectUseCase extends Mock implements DeleteProjectUseCase {}
class MockSecureStorage extends Mock implements SecureStorage {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

const _orgId = 'org_1';

Project _project({
  String id = 'p_1',
  String name = 'Design System',
  String description = 'Visual design system for all apps.',
  int taskCount = 5,
  ProjectStatus status = ProjectStatus.active,
}) =>
    Project(
      id: id,
      orgId: _orgId,
      name: name,
      description: description,
      taskCount: taskCount,
      status: status,
      createdAt: DateTime(2025),
    );

/// Builds a testable [ProjectListPage] wrapped in [ProviderScope] with overrides.
///
/// [notifierState] drives the [projectNotifierProvider] to a specific state.
/// [secureMetadata] controls what [SecureStorage.getSessionMetadata] returns.
Widget _buildPage({
  ProjectListState notifierState = const ProjectListState.loading(),
  Map<String, String>? secureMetadata,
}) {
  final mockGet = MockGetProjectsUseCase();
  final mockCreate = MockCreateProjectUseCase();
  final mockUpdate = MockUpdateProjectUseCase();
  final mockDelete = MockDeleteProjectUseCase();
  final mockStorage = MockSecureStorage();

  when(() => mockStorage.getSessionMetadata())
      .thenAnswer((_) async => secureMetadata ?? {'org_id': _orgId});

  return ProviderScope(
    overrides: [
      secureStorageProvider.overrideWithValue(mockStorage),
      projectNotifierProvider(_orgId).overrideWith(
        (ref) => _FixedProjectNotifier(
          getProjectsUseCase: mockGet,
          createProjectUseCase: mockCreate,
          updateProjectUseCase: mockUpdate,
          deleteProjectUseCase: mockDelete,
          orgId: _orgId,
          fixedState: notifierState,
        ),
      ),
    ],
    child: const MaterialApp(
      home: ProjectListPage(),
    ),
  );
}

/// A [ProjectNotifier] that starts with a fixed state (no actual load).
class _FixedProjectNotifier extends ProjectNotifier {
  _FixedProjectNotifier({
    required super.getProjectsUseCase,
    required super.createProjectUseCase,
    required super.updateProjectUseCase,
    required super.deleteProjectUseCase,
    required super.orgId,
    required ProjectListState fixedState,
  }) : _fixedState = fixedState;

  final ProjectListState _fixedState;

  @override
  ProjectListState get state => _fixedState;

  // Suppress actual async work triggered by the page.
  @override
  Future<void> loadProjects() async {}

  @override
  Future<void> refreshProjects() async {}
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  setUpAll(() {
    registerFallbackValue(_project());
    registerFallbackValue('');
  });

  // ── 23.01 — ProjectCard ───────────────────────────────────────────────────

  group('23.01 — ProjectCard', () {
    testWidgets('renders project name', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectCard(
              project: Project(
                id: 'p_1',
                orgId: 'org_1',
                name: 'Design System',
                description: 'A shared design system',
                taskCount: 3,
                status: ProjectStatus.active,
                createdAt: DateTime(2025),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Design System'), findsOneWidget);
    });

    testWidgets('renders description when non-empty', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectCard(
              project: Project(
                id: 'p_1',
                orgId: 'org_1',
                name: 'Alpha',
                description: 'An important project',
                taskCount: 0,
                status: ProjectStatus.active,
                createdAt: DateTime(2025),
              ),
            ),
          ),
        ),
      );

      expect(find.text('An important project'), findsOneWidget);
    });

    testWidgets('renders task count badge', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectCard(
              project: Project(
                id: 'p_1',
                orgId: 'org_1',
                name: 'Alpha',
                description: '',
                taskCount: 7,
                status: ProjectStatus.active,
                createdAt: DateTime(2025),
              ),
            ),
          ),
        ),
      );

      expect(find.text('7'), findsOneWidget);
    });

    testWidgets('renders Active status chip text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectCard(
              project: Project(
                id: 'p_1',
                orgId: 'org_1',
                name: 'Beta',
                description: '',
                taskCount: 0,
                status: ProjectStatus.active,
                createdAt: DateTime(2025),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Active'), findsOneWidget);
    });

    testWidgets('renders Completed status chip text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectCard(
              project: Project(
                id: 'p_1',
                orgId: 'org_1',
                name: 'Gamma',
                description: '',
                taskCount: 0,
                status: ProjectStatus.completed,
                createdAt: DateTime(2025),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Completed'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectCard(
              project: Project(
                id: 'p_1',
                orgId: 'org_1',
                name: 'Alpha',
                description: '',
                taskCount: 0,
                status: ProjectStatus.active,
                createdAt: DateTime(2025),
              ),
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ProjectCard));
      expect(tapped, isTrue);
    });
  });

  // ── 23.02 / 23.03 — Loading state ────────────────────────────────────────

  group('23.03 — Loading state', () {
    testWidgets('shows CircularProgressIndicator while loading', (tester) async {
      await tester.pumpWidget(
        _buildPage(notifierState: const ProjectListState.loading()),
      );
      await tester.pump(); // process postFrameCallback

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('shows loading text', (tester) async {
      await tester.pumpWidget(
        _buildPage(notifierState: const ProjectListState.loading()),
      );
      await tester.pump();

      expect(find.text('Loading projects…'), findsOneWidget);
    });
  });

  // ── 23.04 — Empty state ───────────────────────────────────────────────────

  group('23.04 — Empty state', () {
    testWidgets('shows empty state title', (tester) async {
      await tester.pumpWidget(
        _buildPage(notifierState: const ProjectListState.empty()),
      );
      await tester.pump();

      expect(find.text('No projects yet'), findsOneWidget);
    });

    testWidgets('shows empty state icon', (tester) async {
      await tester.pumpWidget(
        _buildPage(notifierState: const ProjectListState.empty()),
      );
      await tester.pump();

      expect(find.byIcon(Icons.folder_open_rounded), findsOneWidget);
    });
  });

  // ── 23.05 — Error state ───────────────────────────────────────────────────

  group('23.05 — Error state', () {
    testWidgets('shows error heading', (tester) async {
      await tester.pumpWidget(
        _buildPage(
          notifierState: const ProjectListState.error('Network failed'),
        ),
      );
      await tester.pump();

      expect(find.text('Something went wrong'), findsOneWidget);
    });

    testWidgets('shows error message text', (tester) async {
      await tester.pumpWidget(
        _buildPage(
          notifierState: const ProjectListState.error('Network failed'),
        ),
      );
      await tester.pump();

      expect(find.text('Network failed'), findsOneWidget);
    });

    testWidgets('shows Try Again button in error state', (tester) async {
      await tester.pumpWidget(
        _buildPage(
          notifierState: const ProjectListState.error('Timeout'),
        ),
      );
      await tester.pump();

      expect(find.text('Try Again'), findsOneWidget);
    });
  });

  // ── Success state — project list ──────────────────────────────────────────

  group('Success state — project list', () {
    testWidgets('renders ProjectCard for each project', (tester) async {
      final projects = [
        _project(id: 'p_1', name: 'Alpha'),
        _project(id: 'p_2', name: 'Beta'),
        _project(id: 'p_3', name: 'Gamma'),
      ];

      await tester.pumpWidget(
        _buildPage(
          notifierState: ProjectListState.success(projects),
        ),
      );
      await tester.pump();

      expect(find.byType(ProjectCard), findsNWidgets(3));
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);
      expect(find.text('Gamma'), findsOneWidget);
    });

    testWidgets('renders project count strip', (tester) async {
      final projects = [_project(), _project(id: 'p_2', name: 'Beta')];
      await tester.pumpWidget(
        _buildPage(notifierState: ProjectListState.success(projects)),
      );
      await tester.pump();

      expect(find.text('2 projects'), findsOneWidget);
    });

    testWidgets('renders singular project count strip', (tester) async {
      await tester.pumpWidget(
        _buildPage(notifierState: ProjectListState.success([_project()])),
      );
      await tester.pump();

      expect(find.text('1 project'), findsOneWidget);
    });
  });

  // ── 23.06 — Pull-to-refresh ───────────────────────────────────────────────

  group('23.06 — Pull-to-refresh', () {
    testWidgets('page wraps body in RefreshIndicator', (tester) async {
      await tester.pumpWidget(
        _buildPage(notifierState: ProjectListState.success([_project()])),
      );
      await tester.pump();

      expect(find.byType(RefreshIndicator), findsOneWidget);
    });

    testWidgets('refreshing state shows refresh banner', (tester) async {
      await tester.pumpWidget(
        _buildPage(
          notifierState:
              ProjectListState.refreshing([_project()]),
        ),
      );
      await tester.pump();

      expect(find.text('Refreshing…'), findsOneWidget);
    });
  });

  // ── AppBar ────────────────────────────────────────────────────────────────

  group('AppBar', () {
    testWidgets('displays Projects title', (tester) async {
      await tester.pumpWidget(
        _buildPage(notifierState: const ProjectListState.loading()),
      );
      await tester.pump();

      expect(find.text('Projects'), findsOneWidget);
    });
  });
}
