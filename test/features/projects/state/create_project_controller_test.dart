import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/core/utils/clock.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/projects/state/create_project_controller.dart';
import 'package:taskflow/features/projects/state/create_project_state.dart';

// ---------------------------------------------------------------------------
// Mocks / fakes
// ---------------------------------------------------------------------------

class MockCreateProjectUseCase extends Mock implements CreateProjectUseCase {}

/// Deterministic clock so generated ids/timestamps are predictable.
class _FixedClock implements Clock {
  const _FixedClock(this._now);
  final DateTime _now;
  @override
  DateTime now() => _now;
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

const _orgId = 'org_1';
final _fixedNow = DateTime(2025, 6, 1, 9, 30);

CreateProjectRequest _request({
  String name = 'Growth Initiatives',
  String description = 'Track Q3 growth experiments.',
}) =>
    CreateProjectRequest(name: name, description: description, orgId: _orgId);

Project _projectFallback() => Project(
      id: 'p_x',
      orgId: _orgId,
      name: 'x',
      description: 'x',
      taskCount: 0,
      status: ProjectStatus.active,
      createdAt: _fixedNow,
    );

CreateProjectController _controller(MockCreateProjectUseCase create) =>
    CreateProjectController(
      createProjectUseCase: create,
      clock: _FixedClock(_fixedNow),
    );

void main() {
  late MockCreateProjectUseCase mockCreate;

  setUpAll(() {
    registerFallbackValue(_projectFallback());
  });

  setUp(() {
    mockCreate = MockCreateProjectUseCase();
  });

  group('CreateProjectController', () {
    test('starts in idle state', () {
      expect(_controller(mockCreate).state, isA<CreateProjectIdle>());
    });

    test('submit transitions idle → submitting → success', () async {
      final created = _projectFallback();
      when(() => mockCreate(any())).thenAnswer((_) async => created);

      final controller = _controller(mockCreate);
      final states = <CreateProjectState>[];
      controller.addListener((s) => states.add(s), fireImmediately: false);

      await controller.submit(_request());

      expect(states.first, isA<CreateProjectSubmitting>());
      expect(states.last, isA<CreateProjectSuccess>());
      expect((states.last as CreateProjectSuccess).project, created);
    });

    test('builds project from request with zero tasks and clock timestamp',
        () async {
      Project? captured;
      when(() => mockCreate(any())).thenAnswer((invocation) async {
        captured = invocation.positionalArguments.first as Project;
        return captured!;
      });

      final controller = _controller(mockCreate);
      await controller.submit(
        _request(name: 'Alpha', description: 'A brand new project.'),
      );

      expect(captured, isNotNull);
      expect(captured!.name, 'Alpha');
      expect(captured!.description, 'A brand new project.');
      expect(captured!.orgId, _orgId);
      expect(captured!.taskCount, 0);
      expect(captured!.status, ProjectStatus.active);
      expect(captured!.createdAt, _fixedNow);
    });

    test('submit transitions to error when the use case throws', () async {
      when(() => mockCreate(any())).thenThrow(
        const ValidationException(message: 'Project name already in use.'),
      );

      final controller = _controller(mockCreate);
      await controller.submit(_request());

      expect(controller.state, isA<CreateProjectError>());
      expect(
        (controller.state as CreateProjectError).message,
        'Project name already in use.',
      );
    });

    test('reset returns the controller to idle', () async {
      when(() => mockCreate(any())).thenThrow(
        const ValidationException(message: 'boom'),
      );
      final controller = _controller(mockCreate);
      await controller.submit(_request());
      expect(controller.state, isA<CreateProjectError>());

      controller.reset();
      expect(controller.state, isA<CreateProjectIdle>());
    });
  });
}
