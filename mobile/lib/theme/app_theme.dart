import 'package:flutter/material.dart';

/// CyberShield design tokens + light/dark themes.
class AppColors {
  static const primary = Color(0xFF0A84FF);
  static const success = Color(0xFF34C759);
  static const warning = Color(0xFFFF9500);
  static const danger = Color(0xFFFF3B30);

  // Dark
  static const bgDark = Color(0xFF0B1020);
  static const surfaceDark = Color(0xFF161B2E);
  static const surfaceDark2 = Color(0xFF1F2640);

  // Light
  static const bgLight = Color(0xFFF5F7FB);
  static const surfaceLight = Color(0xFFFFFFFF);

  /// Color for a verdict / risk level string.
  static Color forStatus(String status) {
    switch (status) {
      case 'safe':
      case 'low':
        return success;
      case 'warning':
      case 'medium':
        return warning;
      case 'dangerous':
      case 'high':
        return danger;
      default:
        return primary;
    }
  }

  /// Color for a 0-100 security score.
  static Color forScore(int score) {
    if (score >= 60) return success;
    if (score >= 40) return warning;
    return danger;
  }
}

class AppTheme {
  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        scaffold: AppColors.bgDark,
        surface: AppColors.surfaceDark,
      );

  static ThemeData get light => _build(
        brightness: Brightness.light,
        scaffold: AppColors.bgLight,
        surface: AppColors.surfaceLight,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color scaffold,
    required Color surface,
  }) {
    final isDark = brightness == Brightness.dark;
    final base = ThemeData(brightness: brightness, useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: scaffold,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: brightness,
        primary: AppColors.primary,
        surface: surface,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: isDark ? 0 : 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: isDark ? Colors.white : Colors.black87,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.surfaceDark2 : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: AppColors.primary.withValues(alpha:0.18),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
