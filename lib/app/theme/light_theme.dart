import 'package:flutter/material.dart';
import 'app_theme.dart';

ThemeData createLightTheme() {
  const baseColorScheme = ColorScheme.light(
    primary: AppTheme.lightPrimaryDark,
    onPrimary: Colors.white,
    primaryContainer: AppTheme.lightContainer,
    onPrimaryContainer: Color(0xFF713F12), // Deep Amber text
    secondary: AppTheme.lightAccent,
    onSecondary: Colors.white,
    surface: AppTheme.lightSurface,
    onSurface: AppTheme.lightTextPrimary,
    error: AppTheme.error,
    onError: Colors.white,
    outline: AppTheme.lightBorder,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: baseColorScheme,
    scaffoldBackgroundColor: AppTheme.lightBackground,
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: false,
      backgroundColor: AppTheme.lightSurface,
      foregroundColor: AppTheme.lightTextPrimary,
      surfaceTintColor: Colors.transparent,
      iconTheme: IconThemeData(color: AppTheme.lightTextPrimary),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppTheme.lightPrimary,
      foregroundColor: Color(0xFF451A03), // Deep warm brown text
      elevation: 3,
    ),
    cardTheme: CardThemeData(
      color: AppTheme.lightSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        side: const BorderSide(color: AppTheme.lightBorder, width: 1.2),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: AppTheme.lightPrimary,
        foregroundColor: const Color(0xFF451A03),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.lightPrimaryDark,
        side: const BorderSide(color: AppTheme.lightBorder, width: 1.2),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppTheme.lightSurfaceVariant,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        borderSide: const BorderSide(color: AppTheme.lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        borderSide: const BorderSide(color: AppTheme.lightBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        borderSide: const BorderSide(color: AppTheme.lightPrimaryDark, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        borderSide: const BorderSide(color: AppTheme.error),
      ),
      labelStyle: const TextStyle(color: AppTheme.lightTextSecondary),
      hintStyle: const TextStyle(color: AppTheme.lightTextMuted),
    ),
    dividerTheme: const DividerThemeData(
      color: AppTheme.lightBorder,
      thickness: 1,
      space: 1,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppTheme.lightSurfaceVariant,
      side: const BorderSide(color: AppTheme.lightBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSmall)),
      labelStyle: const TextStyle(color: AppTheme.lightTextPrimary, fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}
