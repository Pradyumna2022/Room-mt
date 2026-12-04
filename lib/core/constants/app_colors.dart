import 'package:flutter/material.dart';

class AppColors {
  // Brand & Accents
  static const Color primary = Color(0xFF2563EB); // Vibrant Royal Blue
  static const Color primaryDark = Color(0xFF1E40AF); // Deep Indigo/Navy
  static const Color primaryLight = Color(0xFFDBEAFE); // Soft Blue 100
  static const Color primaryNavy = Color(0xFF0F172A); // Rich Slate Navy

  // Background & Surfaces (Soft Pearl Canvas for Cushioned Depth)
  static const Color background = Color(0xFFEEF2F9); // Soft Pearl Slate
  static const Color surface = Colors.white; // Elevated Pure White Card
  static const Color surfaceMuted = Color(0xFFE2E8F0); // Subtle Slate Divider/Input
  static const Color surfaceElevated = Color(0xFFF4F7FC);
  static const Color border = Color(0xFFE2E8F0); // Card & Input Borders

  // Typography
  static const Color textPrimary = Color(0xFF0F172A); // Deep Slate
  static const Color textSecondary = Color(0xFF64748B); // Slate Muted
  static const Color textMuted = Color(0xFF94A3B8);

  // Status Colors (Soft Background + Bold Text)
  static const Color success = Color(0xFF10B981); // Emerald Green
  static const Color secondary = success; // Backward compatibility alias
  static const Color successBg = Color(0xFFDCFCE7); // Mint Soft
  static const Color successText = Color(0xFF15803D);

  static const Color warning = Color(0xFFF59E0B); // Amber
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color warningText = Color(0xFFB45309);

  static const Color danger = Color(0xFFEF4444); // Crimson Rose
  static const Color dangerBg = Color(0xFFFEE2E2);
  static const Color dangerText = Color(0xFFB91C1C);

  // Tag & Category Colors
  static const Color roomTagBg = Color(0xFFEEF2FF);
  static const Color roomTagText = Color(0xFF4338CA);
  static const Color roomTagBorder = Color(0xFFC7D2FE);

  // App Bar Gradient - Executive Deep Navy to Royal Blue
  static const LinearGradient appBarGradient = LinearGradient(
    colors: [Color(0xFF0F2B5C), Color(0xFF1D4ED8), Color(0xFF2563EB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient primaryGradient = appBarGradient; // Alias
}
