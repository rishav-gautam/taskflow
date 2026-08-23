import 'package:flutter/material.dart';
import 'app_theme.dart';

ThemeData createDarkTheme() {
  const baseColorScheme = ColorScheme.dark(
    primary: AppTheme.primaryLight,
    onPrimary: Colors.white,
    primaryContainer: AppTheme.darkContainer,
    onPrimaryContainer: AppTheme.darkPrimaryLight,
    secondary: AppTheme.darkAccent,
    onSecondary: AppTheme.darkBackground,
    surface: AppTheme.darkSurface,
    onSurface: AppTheme.darkTextPrimary,
    error: AppTheme.error,
    onError: Colors.white,
    outline: AppTheme.darkBorder,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: baseColorScheme,
    scaffoldBackgroundColor: AppTheme.darkBackground,
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: false,
      backgroundColor: AppTheme.darkSurface,
      foregroundColor: AppTheme.darkTextPrimary,
      surfaceTintColor: Colors.transparent,
      iconTheme: IconThemeData(color: AppTheme.darkTextPrimary),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppTheme.darkPrimary,
      foregroundColor: Colors.white,
      elevation: 4,
    ),
    cardTheme: CardThemeData(
      color: AppTheme.darkSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        side: const BorderSide(color: AppTheme.darkBorder, width: 1.2),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: AppTheme.darkPrimary,
        foregroundColor: Colors.white,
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
        foregroundColor: AppTheme.darkPrimaryLight,
        side: const BorderSide(color: Color(0xFF1E3A8A), width: 1.2),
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
      fillColor: AppTheme.darkSurfaceVariant,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        borderSide: const BorderSide(color: AppTheme.darkBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        borderSide: const BorderSide(color: AppTheme.darkBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        borderSide: const BorderSide(color: AppTheme.darkPrimary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        borderSide: const BorderSide(color: AppTheme.error),
      ),
      labelStyle: const TextStyle(color: AppTheme.darkTextSecondary),
      hintStyle: const TextStyle(color: AppTheme.darkTextMuted),
    ),
    dividerTheme: const DividerThemeData(
      color: AppTheme.darkBorder,
      thickness: 1,
      space: 1,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppTheme.darkSurfaceVariant,
      side: const BorderSide(color: AppTheme.darkBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSmall)),
      labelStyle: const TextStyle(color: AppTheme.darkTextPrimary, fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}
