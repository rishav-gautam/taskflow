import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../di/connectivity_provider.dart';

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(connectivityProvider);
    if (isOnline) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      key: const Key('offline_banner'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF4A3800) : const Color(0xFFFFF3CD),
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF856404) : const Color(0xFFFFEEBA),
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.wifi_off_rounded,
            size: 18,
            color: isDark ? const Color(0xFFFFD97D) : const Color(0xFF856404),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'You are offline. Showing cached data where available.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark ? const Color(0xFFFFD97D) : const Color(0xFF856404),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
