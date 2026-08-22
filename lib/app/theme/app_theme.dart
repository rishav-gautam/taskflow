import 'package:flutter/material.dart';

abstract final class AppTheme {
  // Brand Primary & Accent
  static const Color primary = Color(0xFF6366F1); // Indigo 500
  static const Color primaryDark = Color(0xFF4F46E5); // Indigo 600
  static const Color primaryLight = Color(0xFF818CF8); // Indigo 400
  static const Color secondary = Color(0xFF0EA5E9); // Sky 500
  static const Color secondaryDark = Color(0xFF0284C7); // Sky 600
  static const Color accent = Color(0xFF8B5CF6); // Violet 500

  // Semantic Status Colors
  static const Color statusTodo = Color(0xFF64748B); // Slate 500
  static const Color statusInProgress = Color(0xFF3B82F6); // Blue 500
  static const Color statusReview = Color(0xFFF59E0B); // Amber 500
  static const Color statusDone = Color(0xFF10B981); // Emerald 500

  // Priority Colors
  static const Color priorityLow = Color(0xFF64748B); // Slate 500
  static const Color priorityMedium = Color(0xFF0284C7); // Sky 600
  static const Color priorityHigh = Color(0xFFF97316); // Orange 500
  static const Color priorityUrgent = Color(0xFFEF4444); // Red 500

  // Semantic Alerts & System
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Light Palette Surfaces & Neutrals
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightTextMuted = Color(0xFF94A3B8);

  // Dark Palette Surfaces & Neutrals
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceVariant = Color(0xFF334155);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);

  // Layout & Spacing Constants
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 24.0;

  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;
}
