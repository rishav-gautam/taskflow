import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_theme.dart';
import '../../../debug/mock_scenario.dart';
import '../state/debug_controller.dart';

class DebugSettingsScreen extends ConsumerWidget {
  const DebugSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(debugControllerProvider);
    final controller = ref.read(debugControllerProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
      appBar: AppBar(
        title: const Text('Debug Settings'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pushReplacementNamed('/');
            }
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Active Scenario Banner
          _buildActiveScenarioBanner(context, state.scenario, isDark),
          const SizedBox(height: 20),

          // Connectivity Section
          _buildSectionHeader(context, 'CONNECTIVITY', isDark),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              ),
            ),
            color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
            child: SwitchListTile(
              key: const Key('connectivity_switch_tile'),
              title: const Text('Online Mode'),
              subtitle: Text(
                state.isOnline
                    ? 'Connected to simulated network'
                    : 'Disconnected (Offline simulation)',
              ),
              secondary: Icon(
                state.isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                color: state.isOnline ? AppTheme.statusDone : AppTheme.statusTodo,
              ),
              value: state.isOnline,
              onChanged: (val) {
                controller.setOnline(val);
              },
            ),
          ),
          const SizedBox(height: 20),

          // Error Scenarios Section
          _buildSectionHeader(context, 'ERROR SCENARIOS', isDark),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              ),
            ),
            color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
            child: Column(
              children: [
                _buildScenarioRadioTile(
                  key: 'scenario_normal',
                  title: 'Normal (None)',
                  subtitle: 'Standard operations without injected faults',
                  icon: Icons.check_circle_outline_rounded,
                  value: MockScenario.normal,
                  groupValue: state.scenario,
                  onChanged: (val) => controller.setScenario(val!),
                ),
                const Divider(height: 1),
                _buildScenarioRadioTile(
                  key: 'scenario_offline',
                  title: 'Offline Error',
                  subtitle: 'Simulates network disconnection (throws OfflineException)',
                  icon: Icons.cloud_off_rounded,
                  value: MockScenario.offline,
                  groupValue: state.scenario,
                  onChanged: (val) => controller.setScenario(val!),
                ),
                const Divider(height: 1),
                _buildScenarioRadioTile(
                  key: 'scenario_404',
                  title: '404 Not Found',
                  subtitle: 'Simulates resource missing on server (throws NotFoundException)',
                  icon: Icons.search_off_rounded,
                  value: MockScenario.error404,
                  groupValue: state.scenario,
                  onChanged: (val) => controller.setScenario(val!),
                ),
                const Divider(height: 1),
                _buildScenarioRadioTile(
                  key: 'scenario_timeout',
                  title: 'Request Timeout',
                  subtitle: 'Simulates gateway/request timeout (throws AppTimeoutException)',
                  icon: Icons.timer_off_rounded,
                  value: MockScenario.errorTimeout,
                  groupValue: state.scenario,
                  onChanged: (val) => controller.setScenario(val!),
                ),
                const Divider(height: 1),
                _buildScenarioRadioTile(
                  key: 'scenario_validation',
                  title: 'Validation Error',
                  subtitle: 'Simulates 422 Unprocessable Entity input error',
                  icon: Icons.error_outline_rounded,
                  value: MockScenario.errorValidation,
                  groupValue: state.scenario,
                  onChanged: (val) => controller.setScenario(val!),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Authentication Actions Section
          _buildSectionHeader(context, 'AUTHENTICATION TESTING', isDark),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              ),
            ),
            color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
            child: ListTile(
              key: const Key('expire_token_tile'),
              leading: Icon(
                Icons.lock_clock_rounded,
                color: isDark ? AppTheme.darkPrimaryLight : AppTheme.lightPrimaryDark,
              ),
              title: const Text('Expire Access Token'),
              subtitle: const Text('Forces token expiration to trigger automatic token refresh'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                await controller.expireAccessToken();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Access token expired. Next request will trigger refresh.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 20),

          // Data Management Section
          _buildSectionHeader(context, 'DATA MANAGEMENT', isDark),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              ),
            ),
            color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
            child: ListTile(
              key: const Key('reset_mock_data_tile'),
              leading: const Icon(Icons.restore_rounded, color: Colors.orange),
              title: const Text('Reset Mock Data & Cache'),
              subtitle: const Text('Restores default initial mock data and clears local cache'),
              trailing: state.isResetting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.chevron_right_rounded),
              onTap: state.isResetting
                  ? null
                  : () async {
                      await controller.resetMockData();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Mock data and local cache reset to factory defaults.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
            ),
      ),
    );
  }

  Widget _buildActiveScenarioBanner(BuildContext context, MockScenario scenario, bool isDark) {
    final isNormal = scenario == MockScenario.normal;
    final color = isNormal ? AppTheme.statusDone : AppTheme.statusInProgress;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            isNormal ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
            color: color,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Scenario: ${scenario.name.toUpperCase()}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isNormal
                      ? 'App is operating under normal conditions'
                      : 'Simulating injected fault: ${scenario.name}',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScenarioRadioTile({
    required String key,
    required String title,
    required String subtitle,
    required IconData icon,
    required MockScenario value,
    required MockScenario groupValue,
    required ValueChanged<MockScenario?> onChanged,
  }) {
    return RadioListTile<MockScenario>(
      key: Key(key),
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      secondary: Icon(icon, size: 22),
    );
  }
}
