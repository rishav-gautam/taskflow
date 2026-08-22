import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/utils/clock.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/usecases.dart';
import 'create_project_state.dart';

/// Manages the submission lifecycle of the create-project form.
///
/// State transitions:
///   idle → submitting → success | error
class CreateProjectController extends StateNotifier<CreateProjectState> {
  final CreateProjectUseCase _createProjectUseCase;
  final Clock _clock;

  CreateProjectController({
    required CreateProjectUseCase createProjectUseCase,
    required Clock clock,
  })  : _createProjectUseCase = createProjectUseCase,
        _clock = clock,
        super(const CreateProjectState.idle());

  // ---------------------------------------------------------------------------
  // 25.05 — Submit
  // ---------------------------------------------------------------------------

  /// Submits [request], transitioning through
  /// [CreateProjectSubmitting] → [CreateProjectSuccess] | [CreateProjectError].
  ///
  /// The project id and creation timestamp are assigned here (business layer),
  /// never by the UI. Concurrent submissions are ignored while one is in flight.
  Future<void> submit(CreateProjectRequest request) async {
    if (state is CreateProjectSubmitting) return;
    state = const CreateProjectState.submitting();
    try {
      final now = _clock.now();
      final id = 'p_${now.microsecondsSinceEpoch}';
      final project = request.toProject(id: id, createdAt: now);
      final created = await _createProjectUseCase(project);
      state = CreateProjectState.success(created);
    } on Exception catch (e) {
      state = CreateProjectState.error(ErrorMapper.mapToUserMessage(e));
    }
  }

  /// Resets back to the editable idle state (e.g. to dismiss an error).
  void reset() => state = const CreateProjectState.idle();
}
