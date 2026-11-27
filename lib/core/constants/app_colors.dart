import 'package:material_ui/material_ui.dart';

/// All colours used in FitLife, kept in one place so the UI stays consistent.
class AppColors {
  AppColors._();

  // Brand colours
  static const Color primary = Color(0xFF16A34A);
  static const Color secondary = Color(0xFF0D9488);
  static const Color error = Color(0xFFDC2626);

  // Light theme
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);

  // Dark theme
  static const Color darkBackground = Color(0xFF0B1220);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkText = Color(0xFFE2E8F0);
  static const Color darkBorder = Color(0xFF1F2937);

  // Health category colours
  static const Color steps = Color(0xFF8B5CF6);
  static const Color calories = Color(0xFFF97316);
  static const Color water = Color(0xFF3B82F6);
  static const Color sleep = Color(0xFF6366F1);
  static const Color workout = Color(0xFF16A34A);
}