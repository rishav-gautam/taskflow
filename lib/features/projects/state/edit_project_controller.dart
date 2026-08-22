import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/usecases.dart';
import 'edit_project_state.dart';

/// 26.04 — Drives a single edit-project submission.
///
/// Merges the user-edited fields ([UpdateProjectRequest]) onto the existing
/// project via [UpdateProjectRequest.applyTo], persists through
/// [UpdateProjectUseCase], and exposes idle → submitting → success | error.
class EditProjectController extends StateNotifier<EditProjectState> {
  final UpdateProjectUseCase _updateProjectUseCase;

  EditProjectController({
    required UpdateProjectUseCase updateProjectUseCase,
  })  : _updateProjectUseCase = updateProjectUseCase,
        super(const EditProjectState.idle());

  Future<void> submit({
    required Project original,
    required UpdateProjectRequest request,
  }) async {
    if (state is EditProjectSubmitting) return;
    state = const EditProjectState.submitting();
    try {
      final updated = request.applyTo(original);
      final result = await _updateProjectUseCase(updated);
      // The provider is autoDispose: if the screen was popped while the update
      // was in flight this controller is already disposed, so writing state
      // would throw (debug) or silently no-op (release). Bail out instead.
      if (!mounted) return;
      state = EditProjectState.success(result);
    } on Exception catch (e) {
      if (!mounted) return;
      state = EditProjectState.error(ErrorMapper.mapToUserMessage(e));
    }
  }

  void reset() => state = const EditProjectState.idle();
}
