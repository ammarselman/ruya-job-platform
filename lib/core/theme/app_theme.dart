import 'package:flutter/material.dart';

class AppColors {
  static const jacarandaPurple = Color(0xFF7E57C2);
  static const lavenderLilac = Color(0xFFBAA7E9);
  static const skyBlue = Color(0xFF64B5F6);
  static const leafGreen = Color(0xFF81C784);

  // neutrals
  static const surfaceLight = Color(0xFFF7F8FA);
  static const onSurface = Color(0xFF2F3A4A);
  static const borderLight = Color(0xFFE5E7EB);
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.jacarandaPurple,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.jacarandaPurple,
      onPrimary: Colors.white,
      secondary: AppColors.lavenderLilac,
      onSecondary: AppColors.onSurface,
      tertiary: AppColors.skyBlue,
      onTertiary: Colors.white,
      surface: AppColors.surfaceLight,
      onSurface: AppColors.onSurface,
      outline: AppColors.borderLight,
      // دلالات إضافية:
      error: const Color(0xFFEF5350),
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: 'Inter', // أو الخط المعتمد لديك
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size.fromHeight(48), // صح
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.skyBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lavenderLilac.withOpacity(.25),
        labelStyle: TextStyle(color: scheme.onSurface),
        selectedColor: AppColors.jacarandaPurple.withOpacity(.15),
      ),
      dividerColor: AppColors.borderLight,
    );
  }
}

// امتدادات دلالية للاستخدام السريع
extension AppGradients on ThemeData {
  LinearGradient get brandGradient => const LinearGradient(
        colors: [Color(0xFF7E57C2), Color(0xFF64B5F6)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  LinearGradient get onboardingGradient => const LinearGradient(
        colors: [Color(0xFFBAA7E9), Color(0xFF7E57C2)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
}
