import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';

enum AppButtonVariant {
  primary,
  secondary,
  outline,
  danger,
  ghost,
}

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool isDisabled;
  final Widget? icon;
  final bool fullWidth;
  final double? height;
  final Key? customKey;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
    this.fullWidth = true,
    this.height = 48,
    this.customKey,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveEnabled = !isDisabled && !isLoading && onPressed != null;

    Widget child;
    if (isLoading) {
      child = SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(_getLoadingColor(context)),
        ),
      );
    } else if (icon != null) {
      child = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon!,
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    } else {
      child = Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        overflow: TextOverflow.ellipsis,
      );
    }

    Widget button = switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
          key: customKey,
          onPressed: effectiveEnabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppTheme.primary.withValues(alpha: 0.4),
            disabledForegroundColor: Colors.white.withValues(alpha: 0.6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          child: child,
        ),
      AppButtonVariant.secondary => ElevatedButton(
          key: customKey,
          onPressed: effectiveEnabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accent,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppTheme.accent.withValues(alpha: 0.4),
            disabledForegroundColor: Colors.white.withValues(alpha: 0.6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          child: child,
        ),
      AppButtonVariant.outline => OutlinedButton(
          key: customKey,
          onPressed: effectiveEnabled ? onPressed : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.primary,
            side: const BorderSide(color: AppTheme.primary),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: child,
        ),
      AppButtonVariant.danger => ElevatedButton(
          key: customKey,
          onPressed: effectiveEnabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.statusTodo,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppTheme.statusTodo.withValues(alpha: 0.4),
            disabledForegroundColor: Colors.white.withValues(alpha: 0.6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          child: child,
        ),
      AppButtonVariant.ghost => TextButton(
          key: customKey,
          onPressed: effectiveEnabled ? onPressed : null,
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.primary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: child,
        ),
    };

    if (fullWidth) {
      return SizedBox(
        width: double.infinity,
        height: height,
        child: button,
      );
    }

    if (height != null) {
      return SizedBox(
        height: height,
        child: button,
      );
    }

    return button;
  }

  Color _getLoadingColor(BuildContext context) {
    return switch (variant) {
      AppButtonVariant.outline || AppButtonVariant.ghost => AppTheme.primary,
      _ => Colors.white,
    };
  }
}
