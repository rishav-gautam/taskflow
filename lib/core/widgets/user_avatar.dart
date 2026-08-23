import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';

class UserAvatar extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final double radius;
  final Color? backgroundColor;
  final Color? textColor;
  final double? fontSize;

  const UserAvatar({
    super.key,
    required this.name,
    this.avatarUrl,
    this.radius = 16,
    this.backgroundColor,
    this.textColor,
    this.fontSize,
  });

  String get _initials {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.trim().substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveBgColor = backgroundColor ?? AppTheme.primary.withValues(alpha: 0.15);
    final effectiveTextColor = textColor ?? AppTheme.primary;
    final effectiveFontSize = fontSize ?? (radius * 0.75);

    if (avatarUrl != null && avatarUrl!.trim().isNotEmpty && avatarUrl!.startsWith('http')) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: effectiveBgColor,
        backgroundImage: NetworkImage(avatarUrl!),
        onBackgroundImageError: (_, __) {},
        child: Text(
          _initials,
          style: TextStyle(
            fontSize: effectiveFontSize,
            fontWeight: FontWeight.w700,
            color: effectiveTextColor,
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: effectiveBgColor,
      child: Text(
        _initials,
        style: TextStyle(
          fontSize: effectiveFontSize,
          fontWeight: FontWeight.w700,
          color: effectiveTextColor,
        ),
      ),
    );
  }
}
