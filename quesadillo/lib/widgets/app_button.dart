import 'package:flutter/material.dart';
import 'package:quesadillo/app_colors.dart';

enum AppButtonType() {
  primary,
  secondary,
  text,
}

class const AppButton({
  super.key,
  required final String label,
  required final VoidCallback? onPressed,
  final AppButtonType type = AppButtonType.primary,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    if (type == AppButtonType.text) {
      return SizedBox(
        height: 48,
        child: TextButton(
          onPressed: onPressed,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: enabled ? AppColors.accent : AppColors.onDisabled,
            ),
          ),
        ),
      );
    }
    final (background, shadow, foreground) = switch ((type, enabled)) {
      (_, false) => (
        AppColors.disabled,
        Colors.transparent,
        AppColors.onDisabled,
      ),
      (AppButtonType.secondary, true) => (
        AppColors.turquoise,
        AppColors.turquoiseShadow,
        AppColors.onTurquoise,
      ),
      _ => (AppColors.accent, AppColors.accentShadow, AppColors.onAccent),
    };
    return Container(
      height: 64,
      width: double.infinity,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [BoxShadow(color: shadow, offset: const Offset(0, 4))],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onPressed,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 20,
                height: 1.3,
                fontWeight: FontWeight.w800,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
