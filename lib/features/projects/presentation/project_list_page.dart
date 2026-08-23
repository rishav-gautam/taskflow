import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/theme_mode_provider.dart';
import '../../../core/di/providers.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../domain/entities/entities.dart';
import '../../notifications/state/notification_notifier.dart';
import '../../notifications/state/notification_state.dart';
import '../../projects/state/project_list_state.dart';
import 'widgets/project_card.dart';

/// Displays the organization's project list with loading, empty, error and
/// pull-to-refresh states. Serves as the app's primary dashboard / home page.
class ProjectListPage extends ConsumerStatefulWidget {
  const ProjectListPage({super.key});

  @override
  ConsumerState<ProjectListPage> createState() => _ProjectListPageState();
}

class _ProjectListPageState extends ConsumerState<ProjectListPage> {
  String? _orgId;

  @override
  void initState() {
    super.initState();
    // Derive orgId from the current auth state on mount then trigger load.
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  void _bootstrap() {
    // Fetch orgId from secure storage and trigger the initial load.
    _resolveOrgId();
  }

  Future<void> _resolveOrgId() async {
    final storage = ref.read(secureStorageProvider);
    final metadata = await storage.getSessionMetadata();
    final orgId = metadata?['org_id'];
    if (orgId != null && mounted) {
      setState(() => _orgId = orgId);
      ref.read(projectNotifierProvider(orgId).notifier).loadProjects();
    }
  }

  Future<void> _handleRefresh() async {
    final orgId = _orgId;
    if (orgId == null) return;
    await ref.read(projectNotifierProvider(orgId).notifier).refreshProjects();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final orgId = _orgId;

    final state = orgId != null
        ? ref.watch(projectNotifierProvider(orgId))
        : const ProjectListState.loading();

    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
      appBar: _buildAppBar(context, isDark),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/projects/new'),
        backgroundColor: isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary,
        foregroundColor: isDark ? Colors.white : const Color(0xFF451A03),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Project', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: RefreshIndicator(
              color: isDark ? AppTheme.darkPrimaryLight : AppTheme.lightPrimaryDark,
              backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
              onRefresh: _handleRefresh,
              child: ResponsiveContainer(
                maxWidth: 1200,
                child: _buildBody(context, state, isDark),
              ),
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, bool isDark) {
    return AppBar(
      backgroundColor:
          isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Projects',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
          ),
          if (_orgId != null)
            Text(
              _orgId == 'org_a1b2c3'
                  ? 'Nimbus Digital'
                  : _orgId == 'org_d4e5f6'
                      ? 'Harborlight Studios'
                      : 'Organisation · ${_orgId!}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppTheme.darkTextMuted
                        : AppTheme.lightTextMuted,
                    fontWeight: FontWeight.w500,
                  ),
            ),
        ],
      ),
      actions: [
        IconButton(
          key: const Key('theme_toggle_button'),
          icon: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            color: isDark ? Colors.amber : const Color(0xFF1E293B),
          ),
          tooltip: isDark ? 'Switch to Light Mode (Yellow & White)' : 'Switch to Dark Mode (Blue & Black)',
          onPressed: () {
            ref.read(themeModeProvider.notifier).setThemeMode(
                  isDark ? ThemeMode.light : ThemeMode.dark,
                );
          },
        ),
        IconButton(
          key: const Key('dashboard_nav_button'),
          icon: const Icon(Icons.dashboard_outlined),
          color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          tooltip: 'Dashboard',
          onPressed: () => context.go('/dashboard'),
        ),
        IconButton(
          key: const Key('debug_settings_button'),
          icon: const Icon(Icons.bug_report_outlined),
          color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          tooltip: 'Debug Settings',
          onPressed: () => context.push('/debug'),
        ),
        Consumer(
          builder: (context, ref, _) {
            final notificationState = ref.watch(notificationNotifierProvider);
            final unreadCount = switch (notificationState) {
              NotificationStateSuccess(:final unreadCount) => unreadCount,
              _ => 0,
            };

            return IconButton(
              key: const Key('notifications_button'),
              icon: Badge.count(
                count: unreadCount,
                isLabelVisible: unreadCount > 0,
                child: const Icon(Icons.notifications_none_rounded),
              ),
              color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
              tooltip: 'Notifications',
              onPressed: () => context.go('/notifications'),
            );
          },
        ),
        IconButton(
          key: const Key('profile_nav_button'),
          icon: const Icon(Icons.person_outline_rounded),
          color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          tooltip: 'Profile',
          onPressed: () => context.go('/profile'),
        ),
        const SizedBox(width: AppTheme.spacingXs),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context,
    ProjectListState state,
    bool isDark,
  ) {
    return switch (state) {
      ProjectListStateInitial() => _buildLoadingView(isDark),
      ProjectListStateLoading() => _buildLoadingView(isDark),
      ProjectListStateSuccess(:final projects) =>
        _buildProjectList(context, projects, isDark, isRefreshing: false),
      ProjectListStateRefreshing(:final projects) =>
        _buildProjectList(context, projects, isDark, isRefreshing: true),
      ProjectListStateEmpty() => _buildEmptyView(context, isDark),
      ProjectListStateError(:final message) =>
        _buildErrorView(context, message, isDark),
    };
  }

  // ── 23.03 — Loading state ──────────────────────────────────────────────────

  Widget _buildLoadingView(bool isDark) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 80),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: AppTheme.primary,
                strokeWidth: 2.5,
              ),
              const SizedBox(height: AppTheme.spacingMd),
              Text(
                'Loading projects…',
                style: TextStyle(
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── 23.04 — Empty state ───────────────────────────────────────────────────

  Widget _buildEmptyView(BuildContext context, bool isDark) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 80),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.folder_open_rounded,
                  size: 36,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: AppTheme.spacingMd),
              Text(
                'No projects yet',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.lightTextPrimary,
                    ),
              ),
              const SizedBox(height: AppTheme.spacingXs),
              Text(
                'Projects created for your organisation\nwill appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── 23.05 — Error state ───────────────────────────────────────────────────

  Widget _buildErrorView(BuildContext context, String message, bool isDark) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 80),
        Center(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppTheme.spacingXl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppTheme.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.cloud_off_rounded,
                    size: 36,
                    color: AppTheme.error,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingMd),
                Text(
                  'Something went wrong',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppTheme.darkTextPrimary
                            : AppTheme.lightTextPrimary,
                      ),
                ),
                const SizedBox(height: AppTheme.spacingXs),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingLg),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(160, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusMedium),
                    ),
                  ),
                  onPressed: _handleRefresh,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Project list (success + refreshing) ───────────────────────────────────

  Widget _buildProjectList(
    BuildContext context,
    List<Project> projects,
    bool isDark, {
    required bool isRefreshing,
  }) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // Optional inline refresh indicator bar.
        if (isRefreshing)
          SliverToBoxAdapter(
            child: _RefreshBanner(isDark: isDark),
          ),

        // Stats strip.
        SliverToBoxAdapter(
          child: _StatsStrip(
            total: projects.length,
            isDark: isDark,
          ),
        ),

        // Project cards.
        if (Responsive.isWide(context))
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: Responsive.gridCrossAxisCount(context, mobile: 1, tablet: 2, desktop: 3),
                mainAxisExtent: 200,
                crossAxisSpacing: AppTheme.spacingMd,
                mainAxisSpacing: AppTheme.spacingMd,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final project = projects[index];
                  return ProjectCard(
                    key: ValueKey(project.id),
                    project: project,
                    onTap: () => context.push('/projects/${project.id}'),
                  );
                },
                childCount: projects.length,
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];
              return ProjectCard(
                key: ValueKey(project.id),
                project: project,
                onTap: () => context.push('/projects/${project.id}'),
              );
            },
          ),

        const SliverToBoxAdapter(
          child: SizedBox(height: AppTheme.spacingXl),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helper widgets
// ─────────────────────────────────────────────────────────────────────────────

class _RefreshBanner extends StatelessWidget {
  const _RefreshBanner({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppTheme.spacingMd,
        AppTheme.spacingMd,
        AppTheme.spacingMd,
        0,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMd,
        vertical: AppTheme.spacingSm,
      ),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(
          color: AppTheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(width: AppTheme.spacingSm),
          Text(
            'Refreshing…',
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  const _StatsStrip({required this.total, required this.isDark});
  final int total;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spacingMd,
        AppTheme.spacingMd,
        AppTheme.spacingMd,
        AppTheme.spacingSm,
      ),
      child: Text(
        '$total ${total == 1 ? 'project' : 'projects'}',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
