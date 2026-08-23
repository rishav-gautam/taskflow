import 'package:flutter/material.dart';

abstract final class AppTheme {
  // ── Brand Primary & Accent ──────────────────────────────────────────────
  // Light Mode (Amber / Golden Yellow & White)
  static const Color lightPrimary = Color(0xFFEAB308); // Vibrant Amber/Yellow 500
  static const Color lightPrimaryDark = Color(0xFFCA8A04); // Yellow 600
  static const Color lightPrimaryLight = Color(0xFFFDE047); // Yellow 300
  static const Color lightAccent = Color(0xFFF59E0B); // Amber 500
  static const Color lightContainer = Color(0xFFFEF9C3); // Soft Yellow Container

  // Dark Mode (Electric Blue & Midnight Black)
  static const Color darkPrimary = Color(0xFF3B82F6); // Electric Blue 500
  static const Color darkPrimaryDark = Color(0xFF1D4ED8); // Blue 700
  static const Color darkPrimaryLight = Color(0xFF60A5FA); // Sky/Blue 400
  static const Color darkAccent = Color(0xFF06B6D4); // Cyan 500
  static const Color darkContainer = Color(0xFF1E3A8A); // Deep Blue Container

  // Fallback / standard tokens
  static const Color primary = Color(0xFFEAB308); // Golden Yellow
  static const Color primaryDark = Color(0xFFCA8A04);
  static const Color primaryLight = Color(0xFF60A5FA);
  static const Color secondary = Color(0xFF3B82F6);
  static const Color secondaryDark = Color(0xFF1D4ED8);
  static const Color accent = Color(0xFFF59E0B);

  // ── Semantic Status Colors ───────────────────────────────────────────────
  static const Color statusTodo = Color(0xFF64748B); // Slate 500
  static const Color statusInProgress = Color(0xFF3B82F6); // Blue 500
  static const Color statusReview = Color(0xFFEAB308); // Amber/Yellow 500
  static const Color statusDone = Color(0xFF10B981); // Emerald 500

  // ── Priority Colors ──────────────────────────────────────────────────────
  static const Color priorityLow = Color(0xFF64748B); // Slate 500
  static const Color priorityMedium = Color(0xFF3B82F6); // Blue 500
  static const Color priorityHigh = Color(0xFFF97316); // Orange 500
  static const Color priorityUrgent = Color(0xFFEF4444); // Red 500

  // ── Semantic Alerts & System ────────────────────────────────────────────
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFEAB308);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ── Light Palette (Warm Yellow & Pure White) ────────────────────────────
  static const Color lightBackground = Color(0xFFFAFAF7); // Warm clean off-white
  static const Color lightSurface = Color(0xFFFFFFFF); // Pure White
  static const Color lightSurfaceVariant = Color(0xFFF7F7F2); // Subtle warm surface
  static const Color lightBorder = Color(0xFFE8E8DF); // Warm clean border
  static const Color lightTextPrimary = Color(0xFF18181B); // Rich Dark Slate
  static const Color lightTextSecondary = Color(0xFF52525B); // Muted Dark
  static const Color lightTextMuted = Color(0xFFA1A1AA); // Light Slate

  // ── Dark Palette (Electric Blue & Midnight Obsidian Black) ───────────────
  static const Color darkBackground = Color(0xFF030712); // Midnight Obsidian (Deepest Black)
  static const Color darkSurface = Color(0xFF0B1120); // Dark Midnight Navy Slate
  static const Color darkSurfaceVariant = Color(0xFF131C31); // Elevated Surface
  static const Color darkBorder = Color(0xFF1E293B); // Slate Navy Border
  static const Color darkTextPrimary = Color(0xFFF8FAFC); // Crisp White/Slate
  static const Color darkTextSecondary = Color(0xFF94A3B8); // Cool Slate
  static const Color darkTextMuted = Color(0xFF64748B); // Muted Slate

  // ── Layout & Spacing Constants ──────────────────────────────────────────
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 14.0;
  static const double radiusLarge = 18.0;
  static const double radiusXLarge = 24.0;

  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;
}
