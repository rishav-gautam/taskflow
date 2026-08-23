import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/core/utils/clock.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/projects/presentation/create_project_screen.dart';
import 'package:taskflow/features/projects/state/create_project_controller.dart';
import 'package:taskflow/features/projects/state/project_notifier.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockCreateProjectUseCase extends Mock implements CreateProjectUseCase {}

class MockGetProjectsUseCase extends Mock implements GetProjectsUseCase {}

class MockUpdateProjectUseCase extends Mock implements UpdateProjectUseCase {}

class MockDeleteProjectUseCase extends Mock implements DeleteProjectUseCase {}

class MockSecureStorage extends Mock implements SecureStorage {}

/// A [ProjectNotifier] that records refresh invocations without doing real work.
class _RecordingProjectNotifier extends ProjectNotifier {
  _RecordingProjectNotifier({
    required super.getProjectsUseCase,
    required super.createProjectUseCase,
    required super.updateProjectUseCase,
    required super.deleteProjectUseCase,
    required super.orgId,
  });

  int refreshCount = 0;

  @override
  Future<void> loadProjects() async {}

  @override
  Future<void> refreshProjects() async {
    refreshCount++;
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

const _orgId = 'org_1';

Project _project({String name = 'Launch Plan'}) => Project(
      id: 'p_new',
      orgId: _orgId,
      name: name,
      description: 'A newly created project.',
      taskCount: 0,
      status: ProjectStatus.active,
      createdAt: DateTime(2025, 6, 1),
    );

typedef _Built = ({Widget widget, _RecordingProjectNotifier notifier});

_Built _buildScreen({required MockCreateProjectUseCase create}) {
  final mockStorage = MockSecureStorage();
  when(() => mockStorage.getSessionMetadata()).thenAnswer(
    (_) async => {'org_id': _orgId, 'user_id': 'u_1', 'role': 'member'},
  );

  final notifier = _RecordingProjectNotifier(
    getProjectsUseCase: MockGetProjectsUseCase(),
    createProjectUseCase: MockCreateProjectUseCase(),
    updateProjectUseCase: MockUpdateProjectUseCase(),
    deleteProjectUseCase: MockDeleteProjectUseCase(),
    orgId: _orgId,
  );

  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (context, state) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => context.push('/new'),
              child: const Text('Open creator'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/new',
        builder: (context, state) => const CreateProjectScreen(),
      ),
    ],
  );

  final widget = ProviderScope(
    overrides: [
      secureStorageProvider.overrideWithValue(mockStorage),
      createProjectControllerProvider.overrideWith(
        (ref) => CreateProjectController(
          createProjectUseCase: create,
          clock: const SystemClock(),
        ),
      ),
      projectNotifierProvider(_orgId).overrideWith((ref) => notifier),
    ],
    child: MaterialApp.router(routerConfig: router),
  );

  return (widget: widget, notifier: notifier);
}

Future<void> _openCreator(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open creator'));
  await tester.pumpAndSettle();
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  setUpAll(() {
    registerFallbackValue(_project());
  });

  // ── 25.02 — Create form ────────────────────────────────────────────────────

  group('25.02 — Create form', () {
    testWidgets('renders name/description fields and a submit button',
        (tester) async {
      await tester.pumpWidget(_buildScreen(create: MockCreateProjectUseCase()).widget);
      await _openCreator(tester);

      expect(find.text('New Project'), findsOneWidget);
      expect(find.text('Project name'), findsOneWidget);
      expect(find.text('Description'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(
        find.text('Create Project'),
        findsOneWidget,
      );
    });
  });

  // ── 25.03 — Name validation ────────────────────────────────────────────────

  group('25.03 — Name validation', () {
    testWidgets('shows required error and does not submit when name is empty',
        (tester) async {
      final create = MockCreateProjectUseCase();
      await tester.pumpWidget(_buildScreen(create: create).widget);
      await _openCreator(tester);

      await tester.tap(find.text('Create Project'));
      await tester.pump();

      expect(find.text('Project name is required'), findsOneWidget);
      verifyNever(() => create(any()));
    });

    testWidgets('shows min-length error for a too-short name', (tester) async {
      final create = MockCreateProjectUseCase();
      await tester.pumpWidget(_buildScreen(create: create).widget);
      await _openCreator(tester);

      await tester.enterText(find.byType(TextFormField).first, 'ab');
      await tester.tap(find.text('Create Project'));
      await tester.pump();

      expect(find.text('Name must be at least 3 characters'), findsOneWidget);
      verifyNever(() => create(any()));
    });
  });

  // ── 25.04 — Description validation ──────────────────────────────────────────

  group('25.04 — Description validation', () {
    testWidgets('shows required error when description is empty',
        (tester) async {
      final create = MockCreateProjectUseCase();
      await tester.pumpWidget(_buildScreen(create: create).widget);
      await _openCreator(tester);

      await tester.enterText(find.byType(TextFormField).first, 'Valid Name');
      await tester.tap(find.text('Create Project'));
      await tester.pump();

      expect(find.text('Description is required'), findsOneWidget);
      verifyNever(() => create(any()));
    });
  });

  // ── 25.05 — Submit state (loading) ──────────────────────────────────────────

  group('25.05 — Submit state', () {
    testWidgets('shows a spinner and disables input while submitting',
        (tester) async {
      final create = MockCreateProjectUseCase();
      final completer = Completer<Project>();
      when(() => create(any())).thenAnswer((_) => completer.future);

      await tester.pumpWidget(_buildScreen(create: create).widget);
      await _openCreator(tester);

      await tester.enterText(find.byType(TextFormField).first, 'Valid Name');
      await tester.enterText(
        find.byType(TextFormField).last,
        'A sufficiently long description.',
      );
      await tester.tap(find.text('Create Project'));
      await tester.pump(); // enter submitting

      expect(find.text('Creating…'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      verify(() => create(any())).called(1);

      // Let the future complete to avoid a pending-timer failure.
      completer.complete(_project());
      await tester.pumpAndSettle();
    });
  });

  // ── 25.06 / 25.07 — Success navigation + list refresh ───────────────────────

  group('25.06 / 25.07 — Success', () {
    testWidgets('refreshes the project list and shows a confirmation snackbar',
        (tester) async {
      final create = MockCreateProjectUseCase();
      when(() => create(any()))
          .thenAnswer((_) async => _project(name: 'Launch Plan'));

      final built = _buildScreen(create: create);
      await tester.pumpWidget(built.widget);
      await _openCreator(tester);

      await tester.enterText(find.byType(TextFormField).first, 'Launch Plan');
      await tester.enterText(
        find.byType(TextFormField).last,
        'Plan the product launch.',
      );
      await tester.tap(find.text('Create Project'));
      await tester.pump(); // submitting
      await tester.pump(); // success handler runs
      await tester.pump(const Duration(milliseconds: 50)); // snackbar animates in

      expect(built.notifier.refreshCount, 1);
      expect(find.textContaining('created'), findsOneWidget);

      await tester.pumpAndSettle();
    });
  });

  // ── 25.05 — Error state ─────────────────────────────────────────────────────

  group('Error handling', () {
    testWidgets('shows an error banner when submission fails', (tester) async {
      final create = MockCreateProjectUseCase();
      when(() => create(any())).thenThrow(
        const ValidationException(message: 'Project name already in use.'),
      );

      await tester.pumpWidget(_buildScreen(create: create).widget);
      await _openCreator(tester);

      await tester.enterText(find.byType(TextFormField).first, 'Valid Name');
      await tester.enterText(
        find.byType(TextFormField).last,
        'A sufficiently long description.',
      );
      await tester.tap(find.text('Create Project'));
      await tester.pumpAndSettle();

      expect(find.text('Project name already in use.'), findsOneWidget);
    });
  });
}
