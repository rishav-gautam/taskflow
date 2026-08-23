import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/di/providers.dart';
import '../../../domain/entities/entities.dart';
import '../state/create_project_state.dart';

/// 25.02 — Create-project form screen.
///
/// Collects a project name and description, validates them (25.03 / 25.04),
/// submits through the [createProjectControllerProvider] with a loading state
/// (25.05), and on success pops back to the list (25.06) after triggering a
/// refresh (25.07).
class CreateProjectScreen extends ConsumerStatefulWidget {
  const CreateProjectScreen({super.key});

  @override
  ConsumerState<CreateProjectScreen> createState() =>
      _CreateProjectScreenState();
}

class _CreateProjectScreenState extends ConsumerState<CreateProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _orgId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveOrgId());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  /// Resolves the current organisation from the secure session, mirroring the
  /// project list page. The form cannot be submitted until this is known.
  Future<void> _resolveOrgId() async {
    final storage = ref.read(secureStorageProvider);
    final metadata = await storage.getSessionMetadata();
    final orgId = metadata?['org_id'];
    if (orgId != null && mounted) {
      setState(() => _orgId = orgId);
    }
  }

  void _submit() {
    final orgId = _orgId;
    if (orgId == null) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final request = CreateProjectRequest(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      orgId: orgId,
    );
    ref.read(createProjectControllerProvider.notifier).submit(request);
  }

  void _onStateChanged(
    CreateProjectState? previous,
    CreateProjectState next,
  ) {
    if (next is! CreateProjectSuccess) return;

    // Capture the messenger before popping so the snackbar survives the route
    // change.
    final messenger = ScaffoldMessenger.of(context);

    // 25.07 — Refresh the project list so the new project appears.
    final orgId = _orgId;
    if (orgId != null) {
      ref.read(projectNotifierProvider(orgId).notifier).refreshProjects();
    }

    // 25.06 — Success navigation: pop back to the list.
    if (context.canPop()) context.pop();

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Project "${next.project.name}" created'),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(createProjectControllerProvider);
    ref.listen<CreateProjectState>(
      createProjectControllerProvider,
      _onStateChanged,
    );

    final isSubmitting = state is CreateProjectSubmitting;
    final errorMessage = state is CreateProjectError ? state.message : null;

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
              context.go('/');
            }
          },
        ),
        title: Text(
          'New Project',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppTheme.darkTextPrimary
                    : AppTheme.lightTextPrimary,
              ),
        ),
      ),
      body: SafeArea(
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

                // ── 25.03 — Name field + validation ──────────────────────────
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

                // ── 25.04 — Description field + validation ────────────────────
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

                // ── 25.05 — Submit button with loading state ──────────────────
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
                    label: Text(isSubmitting ? 'Creating…' : 'Create Project'),
                  ),
                ),
              ],
            ),
          ),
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
