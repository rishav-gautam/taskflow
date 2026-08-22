import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/projects/presentation/edit_project_screen.dart';
import 'package:taskflow/features/projects/state/edit_project_controller.dart';
import 'package:taskflow/features/projects/state/project_notifier.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockUpdateProjectUseCase extends Mock implements UpdateProjectUseCase {}

class MockGetProjectUseCase extends Mock implements GetProjectUseCase {}

class MockGetProjectsUseCase extends Mock implements GetProjectsUseCase {}

class MockCreateProjectUseCase extends Mock implements CreateProjectUseCase {}

class MockDeleteProjectUseCase extends Mock implements DeleteProjectUseCase {}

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

Project _project({
  String name = 'Old Name',
  String description = 'The original description text.',
}) =>
    Project(
      id: 'p_1',
      orgId: _orgId,
      name: name,
      description: description,
      taskCount: 3,
      status: ProjectStatus.active,
      createdAt: DateTime(2025, 1, 15),
    );

typedef _Built = ({Widget widget, _RecordingProjectNotifier notifier});

/// Mounts the screen under a real [GoRouter] (home -> pushed edit route) so the
/// screen's `context.canPop()` / `context.pop(true)` resolve exactly as they do
/// in-app. A bare `MaterialApp(home:)` has no GoRouter ancestor and would make
/// `context.canPop()` throw 'No GoRouter found in context'.
_Built _buildScreen({
  required MockUpdateProjectUseCase update,
  Project? initialProject,
  MockGetProjectUseCase? getProject,
}) {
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
              onPressed: () => context.push('/edit'),
              child: const Text('Open editor'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/edit',
        builder: (context, state) =>
            EditProjectScreen(id: 'p_1', initialProject: initialProject),
      ),
    ],
  );

  final widget = ProviderScope(
    overrides: [
      editProjectControllerProvider.overrideWith(
        (ref) => EditProjectController(updateProjectUseCase: update),
      ),
      projectNotifierProvider(_orgId).overrideWith((ref) => notifier),
      if (getProject != null)
        getProjectUseCaseProvider.overrideWithValue(getProject),
    ],
    child: MaterialApp.router(routerConfig: router),
  );

  return (widget: widget, notifier: notifier);
}

/// Pumps the home route, then pushes the edit route so the screen is reached
/// via navigation (leaving a route to pop back to, i.e. canPop() == true).
Future<void> _openEditor(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open editor'));
  await tester.pumpAndSettle();
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  setUpAll(() {
    registerFallbackValue(_project());
  });

  // ── 26.02 — Pre-filled form ────────────────────────────────────────────────

  group('26.02 — Pre-filled form', () {
    testWidgets('pre-fills name/description and shows a save button',
        (tester) async {
      await tester.pumpWidget(
        _buildScreen(update: MockUpdateProjectUseCase(), initialProject: _project())
            .widget,
      );
      await _openEditor(tester);

      expect(find.text('Edit Project'), findsOneWidget);
      expect(find.text('Old Name'), findsOneWidget);
      expect(find.text('The original description text.'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Save Changes'),
        findsOneWidget,
      );
    });

    testWidgets('fetches the project by id when none is passed (deep-link)',
        (tester) async {
      final getProject = MockGetProjectUseCase();
      when(() => getProject.call('p_1')).thenAnswer((_) async => _project());

      await tester.pumpWidget(
        _buildScreen(
          update: MockUpdateProjectUseCase(),
          getProject: getProject,
        ).widget,
      );
      await _openEditor(tester);

      verify(() => getProject.call('p_1')).called(1);
      expect(find.text('Old Name'), findsOneWidget);
    });

    testWidgets('shows a load-error view when the deep-link fetch fails',
        (tester) async {
      final getProject = MockGetProjectUseCase();
      when(() => getProject.call('p_1')).thenThrow(
        const NotFoundException(message: 'Project not found.'),
      );

      await tester.pumpWidget(
        _buildScreen(
          update: MockUpdateProjectUseCase(),
          getProject: getProject,
        ).widget,
      );
      await _openEditor(tester);

      expect(find.text('Failed to load project'), findsOneWidget);
      expect(find.text('Project not found.'), findsOneWidget);
      // The form is not rendered on a load failure.
      expect(find.byType(TextFormField), findsNothing);
    });
  });

  // ── 26.03 — Validation ─────────────────────────────────────────────────────

  group('26.03 — Validation', () {
    testWidgets('blocks submit and shows an error when name is cleared',
        (tester) async {
      final update = MockUpdateProjectUseCase();
      await tester.pumpWidget(
        _buildScreen(update: update, initialProject: _project()).widget,
      );
      await _openEditor(tester);

      await tester.enterText(find.byType(TextFormField).first, '');
      await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
      await tester.pump();

      expect(find.text('Project name is required'), findsOneWidget);
      verifyNever(() => update(any()));
    });

    testWidgets('rejects a too-short name (min 3)', (tester) async {
      final update = MockUpdateProjectUseCase();
      await tester.pumpWidget(
        _buildScreen(update: update, initialProject: _project()).widget,
      );
      await _openEditor(tester);

      await tester.enterText(find.byType(TextFormField).first, 'ab');
      await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
      await tester.pump();

      expect(find.text('Name must be at least 3 characters'), findsOneWidget);
      verifyNever(() => update(any()));
    });

    testWidgets('blocks submit and shows an error when description is cleared',
        (tester) async {
      final update = MockUpdateProjectUseCase();
      await tester.pumpWidget(
        _buildScreen(update: update, initialProject: _project()).widget,
      );
      await _openEditor(tester);

      await tester.enterText(find.byType(TextFormField).last, '');
      await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
      await tester.pump();

      expect(find.text('Description is required'), findsOneWidget);
      verifyNever(() => update(any()));
    });

    testWidgets('rejects a too-short description (min 10)', (tester) async {
      final update = MockUpdateProjectUseCase();
      await tester.pumpWidget(
        _buildScreen(update: update, initialProject: _project()).widget,
      );
      await _openEditor(tester);

      await tester.enterText(find.byType(TextFormField).last, 'too short');
      await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
      await tester.pump();

      expect(
        find.text('Description must be at least 10 characters'),
        findsOneWidget,
      );
      verifyNever(() => update(any()));
    });
  });

  // ── 26.04 — Submit state ───────────────────────────────────────────────────

  group('26.04 — Submit state', () {
    testWidgets('shows a spinner while submitting', (tester) async {
      final update = MockUpdateProjectUseCase();
      final completer = Completer<Project>();
      when(() => update(any())).thenAnswer((_) => completer.future);

      await tester.pumpWidget(
        _buildScreen(update: update, initialProject: _project()).widget,
      );
      await _openEditor(tester);

      await tester.enterText(
        find.byType(TextFormField).first,
        'A New Project Name',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
      await tester.pump(); // enter submitting

      expect(find.text('Saving…'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      verify(() => update(any())).called(1);

      // Complete so the success path runs; drain the snackbar auto-dismiss
      // timer to avoid a pending-timer teardown failure.
      completer.complete(_project(name: 'A New Project Name'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });

  // ── 26.05 — Success (refresh + pop + confirmation) ──────────────────────────

  group('26.05 — Success', () {
    testWidgets('refreshes the list, pops back, and shows a snackbar',
        (tester) async {
      final update = MockUpdateProjectUseCase();
      when(() => update(any()))
          .thenAnswer((_) async => _project(name: 'Renamed'));

      final built = _buildScreen(update: update, initialProject: _project());
      await tester.pumpWidget(built.widget);
      await _openEditor(tester);

      await tester.enterText(find.byType(TextFormField).first, 'Renamed');
      await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
      await tester.pump(); // submitting
      await tester.pump(); // success handler runs (refresh + pop + snackbar)
      await tester.pump(const Duration(milliseconds: 350)); // animate in

      expect(built.notifier.refreshCount, 1);
      expect(find.textContaining('updated'), findsOneWidget);

      // Drain the snackbar timer, then confirm we popped back off the editor.
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(find.byType(EditProjectScreen), findsNothing);
      expect(find.text('Open editor'), findsOneWidget);
    });
  });

  // ── Error handling ──────────────────────────────────────────────────────────

  group('Error handling', () {
    testWidgets('shows an error banner when the update fails', (tester) async {
      final update = MockUpdateProjectUseCase();
      when(() => update(any())).thenThrow(
        const NotFoundException(message: 'Project not found.'),
      );

      await tester.pumpWidget(
        _buildScreen(update: update, initialProject: _project()).widget,
      );
      await _openEditor(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
      await tester.pumpAndSettle();

      expect(find.text('Project not found.'), findsOneWidget);
      // Still on the editor — a failed save must not pop.
      expect(find.byType(EditProjectScreen), findsOneWidget);
    });
  });
}
