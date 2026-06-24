// lib/core/theme/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary
  static const jacarandaPurple = Color(0xFF7E57C2); // Primary
  static const lavenderLilac = Color(0xFFBAA7E9); // Primary Variant

  // Accents
  static const skyBlue = Color(0xFF64B5F6); // Accent / Info
  static const leafGreen = Color(0xFF81C784); // Success

  // Neutrals
  static const white = Color(0xFFFFFFFF);
  static const gray100 = Color(0xFFF2F3F6);
  static const gray300 = Color(0xFFD6DAE0);
  static const gray700 = Color(0xFF3D434D);
  static const gray500 = Color(0xFF959CAA);

  // Gradients جاهزة
  static const onboardingGradient = LinearGradient(
    colors: [jacarandaPurple, lavenderLilac],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const splashBg = LinearGradient(
    colors: [Color(0xFFEFF0FA), Color(0xFFF7F8FA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
