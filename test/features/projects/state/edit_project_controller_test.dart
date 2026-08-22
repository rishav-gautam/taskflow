import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/projects/state/edit_project_controller.dart';
import 'package:taskflow/features/projects/state/edit_project_state.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockUpdateProjectUseCase extends Mock implements UpdateProjectUseCase {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

final _createdAt = DateTime(2025, 1, 15, 10);

Project _original() => Project(
      id: 'p_1',
      orgId: 'org_1',
      name: 'Old Name',
      description: 'Old description text.',
      taskCount: 7,
      status: ProjectStatus.completed,
      createdAt: _createdAt,
    );

UpdateProjectRequest _request({
  String name = 'New Name',
  String description = 'A freshly edited description.',
}) =>
    UpdateProjectRequest(name: name, description: description);

EditProjectController _controller(MockUpdateProjectUseCase update) =>
    EditProjectController(updateProjectUseCase: update);

void main() {
  late MockUpdateProjectUseCase mockUpdate;

  setUpAll(() {
    registerFallbackValue(_original());
  });

  setUp(() {
    mockUpdate = MockUpdateProjectUseCase();
  });

  group('EditProjectController', () {
    test('starts in idle state', () {
      expect(_controller(mockUpdate).state, isA<EditProjectIdle>());
    });

    test('submit transitions idle → submitting → success', () async {
      when(() => mockUpdate(any())).thenAnswer((i) async {
        return i.positionalArguments.first as Project;
      });

      final controller = _controller(mockUpdate);
      final states = <EditProjectState>[];
      controller.addListener((s) => states.add(s), fireImmediately: false);

      await controller.submit(original: _original(), request: _request());

      expect(states.first, isA<EditProjectSubmitting>());
      expect(states.last, isA<EditProjectSuccess>());
    });

    test(
        'applies edited fields via copyWith, preserving identity/server fields',
        () async {
      Project? captured;
      when(() => mockUpdate(any())).thenAnswer((invocation) async {
        captured = invocation.positionalArguments.first as Project;
        return captured!;
      });

      final controller = _controller(mockUpdate);
      await controller.submit(
        original: _original(),
        request: _request(
          name: 'Renamed Project',
          description: 'Updated description contents.',
        ),
      );

      expect(captured, isNotNull);
      // Edited fields changed…
      expect(captured!.name, 'Renamed Project');
      expect(captured!.description, 'Updated description contents.');
      // …everything else preserved from the original.
      expect(captured!.id, 'p_1');
      expect(captured!.orgId, 'org_1');
      expect(captured!.taskCount, 7);
      expect(captured!.status, ProjectStatus.completed);
      expect(captured!.createdAt, _createdAt);
    });

    test('exposes the persisted project on success', () async {
      final persisted = _original().copyWith(name: 'Server Name');
      when(() => mockUpdate(any())).thenAnswer((_) async => persisted);

      final controller = _controller(mockUpdate);
      await controller.submit(original: _original(), request: _request());

      expect(controller.state, isA<EditProjectSuccess>());
      expect((controller.state as EditProjectSuccess).project, persisted);
    });

    test('submit transitions to error when the use case throws', () async {
      when(() => mockUpdate(any())).thenThrow(
        const NotFoundException(message: 'Project not found.'),
      );

      final controller = _controller(mockUpdate);
      await controller.submit(original: _original(), request: _request());

      expect(controller.state, isA<EditProjectError>());
      expect(
        (controller.state as EditProjectError).message,
        'Project not found.',
      );
    });

    test('does not write state when disposed mid-flight', () async {
      final completer = Completer<Project>();
      when(() => mockUpdate(any())).thenAnswer((_) => completer.future);

      final controller = _controller(mockUpdate);
      final pending =
          controller.submit(original: _original(), request: _request());
      expect(controller.state, isA<EditProjectSubmitting>());

      // Simulate the autoDispose provider disposing the controller because the
      // screen was popped while the update was still in flight.
      controller.dispose();
      completer.complete(_original());

      // Must complete without throwing a "used after dispose" StateError.
      await expectLater(pending, completes);
    });

    test('reset returns the controller to idle', () async {
      when(() => mockUpdate(any())).thenThrow(
        const NotFoundException(message: 'boom'),
      );
      final controller = _controller(mockUpdate);
      await controller.submit(original: _original(), request: _request());
      expect(controller.state, isA<EditProjectError>());

      controller.reset();
      expect(controller.state, isA<EditProjectIdle>());
    });
  });
}
