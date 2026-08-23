import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/theme_mode_provider.dart';
import '../../../core/di/providers.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../domain/entities/enums.dart';
import '../domain/user_profile.dart';
import '../state/profile_notifier.dart';
import '../state/profile_state.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
      appBar: AppBar(
        title: const Text('Profile & Settings', style: TextStyle(fontWeight: FontWeight.w700)),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back to Projects',
          onPressed: () => context.go('/'),
        ),
      ),
      body: ResponsiveContainer(
        maxWidth: 800,
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: switch (state) {
                ProfileStateInitial() || ProfileStateLoading() =>
                  const Center(child: CircularProgressIndicator()),
                ProfileStateError(:final message) => _buildErrorView(context, ref, message, isDark),
                ProfileStateSuccess(:final profile) => _buildContentView(context, ref, profile, isDark),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(BuildContext context, WidgetRef ref, String message, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: AppTheme.statusTodo, size: 56),
            const SizedBox(height: 16),
            Text(
              'Failed to load profile',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              key: const Key('profile_retry_button'),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              onPressed: () => ref.read(profileNotifierProvider.notifier).loadProfile(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentView(BuildContext context, WidgetRef ref, UserProfile profile, bool isDark) {
    final currentThemeMode = ref.watch(themeModeProvider);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      children: [
        // 1. User Header Card
        _buildUserHeaderCard(context, profile, isDark),
        const SizedBox(height: 20),

        // 2. Organization Section
        _buildSectionHeader(context, 'Workspace', isDark),
        const SizedBox(height: 8),
        _buildWorkspaceCard(context, profile, isDark),
        const SizedBox(height: 24),

        // 3. Appearance Section
        _buildSectionHeader(context, 'Appearance', isDark),
        const SizedBox(height: 8),
        _buildAppearanceCard(context, ref, currentThemeMode, isDark),
        const SizedBox(height: 24),

        // 4. Developer Tools Section
        _buildSectionHeader(context, 'Developer Tools', isDark),
        const SizedBox(height: 8),
        _buildDeveloperToolsCard(context, isDark),
        const SizedBox(height: 32),

        // 5. Logout Button
        _buildLogoutButton(context, ref, isDark),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
      ),
    );
  }

  Widget _buildUserHeaderCard(BuildContext context, UserProfile profile, bool isDark) {
    final isAdmin = profile.role == UserRole.orgAdmin;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
      ),
      color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar
            CircleAvatar(
              radius: 40,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
              child: Text(
                profile.initials,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Name
            Text(
              profile.name,
              key: const Key('profile_name_text'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                  ),
            ),
            const SizedBox(height: 4),

            // Email
            Text(
              profile.email,
              key: const Key('profile_email_text'),
              style: TextStyle(
                fontSize: 14,
                color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 12),

            // Role Badge
            Container(
              key: const Key('profile_role_badge'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: (isAdmin ? AppTheme.primary : AppTheme.lightTextMuted).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: (isAdmin ? AppTheme.primary : AppTheme.lightTextMuted).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isAdmin ? Icons.shield_outlined : Icons.person_outline_rounded,
                    size: 14,
                    color: isAdmin ? AppTheme.primary : (isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    profile.roleDisplayName,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isAdmin ? AppTheme.primary : (isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkspaceCard(BuildContext context, UserProfile profile, bool isDark) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
      ),
      color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.corporate_fare_rounded, color: AppTheme.accent, size: 22),
        ),
        title: Text(
          profile.orgName,
          key: const Key('profile_org_name_text'),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
        ),
        subtitle: Text(
          'Organization ID: ${profile.orgId}',
          key: const Key('profile_org_id_text'),
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildAppearanceCard(
    BuildContext context,
    WidgetRef ref,
    ThemeMode currentThemeMode,
    bool isDark,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
      ),
      color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Theme Mode',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                key: const Key('theme_mode_segmented_button'),
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto_rounded, size: 16),
                    label: Text('System', style: TextStyle(fontSize: 12)),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_rounded, size: 16),
                    label: Text('Light', style: TextStyle(fontSize: 12)),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_rounded, size: 16),
                    label: Text('Dark', style: TextStyle(fontSize: 12)),
                  ),
                ],
                selected: {currentThemeMode},
                onSelectionChanged: (Set<ThemeMode> newSelection) {
                  ref.read(themeModeProvider.notifier).setThemeMode(newSelection.first);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeveloperToolsCard(BuildContext context, bool isDark) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
      ),
      color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
      child: ListTile(
        key: const Key('profile_debug_settings_tile'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.bug_report_outlined, color: AppTheme.primary, size: 22),
        ),
        title: Text(
          'Debug Settings',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
        ),
        subtitle: Text(
          'Simulate mock scenarios & faults',
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
        ),
        onTap: () => context.push('/debug'),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref, bool isDark) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        key: const Key('profile_logout_button'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.statusTodo,
          side: const BorderSide(color: AppTheme.statusTodo),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: const Text(
          'Log Out',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        onPressed: () => _confirmLogout(context, ref),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('logout_confirmation_dialog'),
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out of your account?'),
        actions: [
          TextButton(
            key: const Key('logout_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            key: const Key('logout_confirm_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.statusTodo,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(authNotifierProvider.notifier).logout();
    }
  }
}
