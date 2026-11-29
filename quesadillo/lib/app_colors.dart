import 'package:flutter/material.dart';

class AppColors() {
  static const primary = Color(0xFF6D2FD2);
  static const primaryLight = Color(0xFF8B57E3);
  static const onPrimaryMuted = Color(0xFFE4D6FA);
  static const primaryContainer = Color(0xFFEFE6FC);
  static const accent = Color(0xFFFAC754);
  static const accentShadow = Color(0xFFD49A1E);
  static const onAccent = Color(0xFF2B1A00);
  static const turquoise = Color(0xFF1FB5A8);
  static const turquoiseShadow = Color(0xFF13867C);
  static const onTurquoise = Color(0xFF06332F);
  static const success = Color(0xFF7CC242);
  static const onSuccess = Color(0xFF1C3608);
  static const error = Color(0xFFD7263D);
  static const text = Color(0xFF1D1B20);
  static const textMuted = Color(0xFF625B71);
  static const outline = Color(0xFFD6CEE3);
  static const tileBorder = Color(0xFFE4D6FA);
  static const surfaceVariant = Color(0xFFF4F1F8);
  static const disabled = Color(0xFF9A7FD0);
  static const onDisabled = Color(0xFFD9CCF3);
  static const locked = Color(0xFF9E9E9E);
  static const lockedSurface = Color(0xFFEEEEEE);
  static const lockedRing = Color(0xFFD6D6D6);
  static const tint = Color(0xFFF3ECFD);
  static const tintLime = Color(0xFFEAF6DE);
  static const tintChili = Color(0xFFFBE3E6);
  static const tintYellow = Color(0xFFFFF4D6);
  static const tintTurquoise = Color(0xFFDDF5F2);

  static Color section(String id) {
    return switch (id) {
      'sql' => turquoise,
      'python' => accent,
      _ => success,
    };
  }

  static IconData sectionIcon(String id) {
    return switch (id) {
      'sql' => Icons.storage_rounded,
      'python' => Icons.code_rounded,
      _ => Icons.grid_on_rounded,
    };
  }

  static String sectionTitle(String id) {
    return switch (id) {
      'sql' => 'SQL',
      'python' => 'Python',
      _ => 'Excel',
    };
  }
}
