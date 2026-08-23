import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/providers.dart';
import '../../data/datasources/secure_storage.dart';

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final SecureStorage _secureStorage;

  ThemeModeNotifier(this._secureStorage) : super(ThemeMode.system) {
    loadSavedThemeMode();
  }

  Future<void> loadSavedThemeMode() async {
    try {
      final savedMode = await _secureStorage.getThemeMode();
      if (savedMode != null) {
        state = switch (savedMode) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        };
      }
    } catch (_) {
      // Fallback to system on error
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    try {
      await _secureStorage.saveThemeMode(mode.name);
    } catch (_) {
      // Ignore storage errors in memory
    }
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return ThemeModeNotifier(storage);
});
