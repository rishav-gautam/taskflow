import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/di/providers.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../domain/entities/entities.dart';
import '../state/edit_project_state.dart';

/// 26.02 — Edit-project form screen.
///
/// Pre-fills the name/description from the existing project (passed via
/// `extra`, or fetched by id for deep-links), validates (26.03), submits
/// through [editProjectControllerProvider] with a loading state, and on
/// success (26.05) refreshes the project list, pops back to details signalling
/// a change, and shows a confirmation snackbar.
class EditProjectScreen extends ConsumerStatefulWidget {
  const EditProjectScreen({
    super.key,
    required this.id,
    this.initialProject,
  });

  final String id;

  /// The project to edit, supplied by the details screen to avoid a refetch.
  /// When null (e.g. a deep-link), the project is loaded by [id].
  final Project? initialProject;

  @override
  ConsumerState<EditProjectScreen> createState() => _EditProjectScreenState();
}

class _EditProjectScreenState extends ConsumerState<EditProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  Project? _project;
  bool _loadingProject = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialProject;
    if (initial != null) {
      _project = initial;
      _prefill(initial);
    } else {
      _loadingProject = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _fetchProject());
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _prefill(Project project) {
    _nameController.text = project.name;
    _descriptionController.text = project.description;
  }

  /// Deep-link fallback: load the project by id when it was not handed in.
  Future<void> _fetchProject() async {
    try {
      final project = await ref.read(getProjectUseCaseProvider).call(widget.id);
      if (!mounted) return;
      setState(() {
        _project = project;
        _loadingProject = false;
      });
      _prefill(project);
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = ErrorMapper.mapToUserMessage(e);
        _loadingProject = false;
      });
    }
  }

  void _submit() {
    final project = _project;
    if (project == null) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final request = UpdateProjectRequest(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
    );
    ref.read(editProjectControllerProvider.notifier).submit(
          original: project,
          request: request,
        );
  }

  void _onStateChanged(EditProjectState? previous, EditProjectState next) {
    if (next is! EditProjectSuccess) return;

    // Capture the messenger before popping so the snackbar survives the route
    // change.
    final messenger = ScaffoldMessenger.of(context);

    // 26.05 — Refresh the project list so the edited project appears updated.
    ref
        .read(projectNotifierProvider(next.project.orgId).notifier)
        .refreshProjects();

    // Pop back to details, signalling a change so it reloads its header.
    if (context.canPop()) {
      context.pop(true);
    } else {
      context.go('/projects/${next.project.id}');
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Project "${next.project.name}" updated'),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(editProjectControllerProvider);
    ref.listen<EditProjectState>(
      editProjectControllerProvider,
      _onStateChanged,
    );

    final isSubmitting = state is EditProjectSubmitting;
    final errorMessage = state is EditProjectError ? state.message : null;

    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/projects/${widget.id}');
            }
          },
        ),
        title: Text(
          'Edit Project',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppTheme.darkTextPrimary
                    : AppTheme.lightTextPrimary,
              ),
        ),
      ),
      body: _buildBody(context, isDark, isSubmitting, errorMessage),
    );
  }

  Widget _buildBody(
    BuildContext context,
    bool isDark,
    bool isSubmitting,
    String? errorMessage,
  ) {
    if (_loadingProject) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      );
    }
    if (_loadError != null) {
      return _buildLoadError(context, isDark);
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Error banner (submit-level failures).
              if (errorMessage != null) ...[
                _ErrorBanner(message: errorMessage),
                const SizedBox(height: AppTheme.spacingMd),
              ],

              // ── 26.03 — Name field + validation ──────────────────────────
              Text('Project name', style: _labelStyle(context, isDark)),
              const SizedBox(height: AppTheme.spacingXs),
              TextFormField(
                controller: _nameController,
                enabled: !isSubmitting,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                maxLength: 60,
                decoration: _inputDecoration(
                  hint: 'e.g. Mobile App Redesign',
                  icon: Icons.folder_outlined,
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) return 'Project name is required';
                  if (trimmed.length < 3) {
                    return 'Name must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spacingSm),

              // ── 26.03 — Description field + validation ────────────────────
              Text('Description', style: _labelStyle(context, isDark)),
              const SizedBox(height: AppTheme.spacingXs),
              TextFormField(
                controller: _descriptionController,
                enabled: !isSubmitting,
                keyboardType: TextInputType.multiline,
                minLines: 3,
                maxLines: 6,
                maxLength: 240,
                decoration: _inputDecoration(
                  hint: 'What is this project about?',
                  icon: Icons.notes_rounded,
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) return 'Description is required';
                  if (trimmed.length < 10) {
                    return 'Description must be at least 10 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spacingLg),

              // ── 26.04 — Submit button with loading state ──────────────────
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary,
                    foregroundColor: isDark ? Colors.white : const Color(0xFF451A03),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusMedium),
                    ),
                  ),
                  onPressed: isSubmitting ? null : _submit,
                  icon: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.check_rounded, size: 20),
                  label: Text(isSubmitting ? 'Saving…' : 'Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadError(BuildContext context, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 48, color: AppTheme.error),
            const SizedBox(height: AppTheme.spacingMd),
            Text(
              'Failed to load project',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: isDark
                        ? AppTheme.darkTextPrimary
                        : AppTheme.lightTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingXs),
            Text(
              _loadError!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.lightTextSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle? _labelStyle(BuildContext context, bool isDark) {
    return Theme.of(context).textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: isDark
              ? AppTheme.darkTextSecondary
              : AppTheme.lightTextSecondary,
        );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingSm),
      decoration: BoxDecoration(
        color: AppTheme.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        border: Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppTheme.error, size: 20),
          const SizedBox(width: AppTheme.spacingSm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppTheme.error,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
