import 'package:flutter/material.dart';
import 'package:quesadillo/app_colors.dart';

class AppTheme() {
  static const code = TextStyle(
    fontFamily: 'RobotoMono',
    fontSize: 15,
    height: 1.5,
    color: AppColors.text,
  );

  static const caption = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 2,
  );

  static ThemeData data() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Nunito',
      scaffoldBackgroundColor: AppColors.tint,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        primaryContainer: AppColors.primaryContainer,
        onPrimaryContainer: AppColors.text,
        secondary: AppColors.accent,
        onSecondary: AppColors.onAccent,
        tertiary: AppColors.turquoise,
        onTertiary: AppColors.onTurquoise,
        error: AppColors.error,
        onError: Colors.white,
        surface: Colors.white,
        onSurface: AppColors.text,
        surfaceContainerHighest: AppColors.surfaceVariant,
        onSurfaceVariant: AppColors.textMuted,
        outline: AppColors.outline,
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(fontSize: 40, fontWeight: FontWeight.w700),
        headlineMedium: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
        headlineSmall: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
        titleLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(fontSize: 18, height: 26 / 18),
        bodyMedium: TextStyle(fontSize: 16, height: 24 / 16),
        labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        labelSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.accent,
        surfaceTintColor: Colors.transparent,
        height: 76,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 14,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w400,
            color: AppColors.text,
          ),
        ),
        iconTheme: const WidgetStatePropertyAll(
          IconThemeData(color: AppColors.text),
        ),
      ),
    );
  }
}
