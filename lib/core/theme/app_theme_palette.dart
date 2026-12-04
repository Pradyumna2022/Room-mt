import 'package:flutter/material.dart';

/// Theme-aware color palette attached to both Light and Dark ThemeData.
/// Guarantees dark text on light surfaces and crisp white text on dark surfaces.
class AppThemePalette extends ThemeExtension<AppThemePalette> {
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color inputFill;
  final Color border;

  final Color cardGradientStart;
  final Color cardGradientEnd;
  final Color topHighlightShadow;
  final Color bottomDepthShadow;

  final Color recessedTintNeutral;
  final Color recessedShadowNeutral;
  final Color recessedTintSuccess;
  final Color recessedShadowSuccess;
  final Color recessedTintWarning;
  final Color recessedShadowWarning;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  final Color primarySoftBg;
  final Color primaryOnSoft;
  final Color successSoftBg;
  final Color successOnSoft;
  final Color warningSoftBg;
  final Color warningOnSoft;
  final Color dangerSoftBg;
  final Color dangerOnSoft;
  final Color roomTagBg;
  final Color roomTagText;

  const AppThemePalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceMuted,
    required this.inputFill,
    required this.border,
    required this.cardGradientStart,
    required this.cardGradientEnd,
    required this.topHighlightShadow,
    required this.bottomDepthShadow,
    required this.recessedTintNeutral,
    required this.recessedShadowNeutral,
    required this.recessedTintSuccess,
    required this.recessedShadowSuccess,
    required this.recessedTintWarning,
    required this.recessedShadowWarning,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primarySoftBg,
    required this.primaryOnSoft,
    required this.successSoftBg,
    required this.successOnSoft,
    required this.warningSoftBg,
    required this.warningOnSoft,
    required this.dangerSoftBg,
    required this.dangerOnSoft,
    required this.roomTagBg,
    required this.roomTagText,
  });

  static const AppThemePalette light = AppThemePalette(
    background: Color(0xFFEEF2F9),
    surface: Colors.white,
    surfaceElevated: Color(0xFFF4F7FC),
    surfaceMuted: Color(0xFFF1F5F9),
    inputFill: Color(0xFFF3F6FC),
    border: Color(0xFFE2E8F0),
    cardGradientStart: Color(0xFFFFFFFF),
    cardGradientEnd: Color(0xFFF3F6FC),
    topHighlightShadow: Color(0xF5FFFFFF),
    bottomDepthShadow: Color(0xB8C8D3E6),
    recessedTintNeutral: Color(0xFFE9EFF8),
    recessedShadowNeutral: Color(0xFFC6D2E6),
    recessedTintSuccess: Color(0xFFEAF7F0),
    recessedShadowSuccess: Color(0xFFC0DFCF),
    recessedTintWarning: Color(0xFFFEF5DF),
    recessedShadowWarning: Color(0xFFE2C383),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF64748B),
    textMuted: Color(0xFF94A3B8),
    primarySoftBg: Color(0xFFDBEAFE),
    primaryOnSoft: Color(0xFF1E40AF),
    successSoftBg: Color(0xFFDCFCE7),
    successOnSoft: Color(0xFF15803D),
    warningSoftBg: Color(0xFFFEF3C7),
    warningOnSoft: Color(0xFFB45309),
    dangerSoftBg: Color(0xFFFEE2E2),
    dangerOnSoft: Color(0xFFB91C1C),
    roomTagBg: Color(0xFFE0E7FF),
    roomTagText: Color(0xFF3730A3),
  );

  static const AppThemePalette dark = AppThemePalette(
    background: Color(0xFF0B1120),
    surface: Color(0xFF151E32),
    surfaceElevated: Color(0xFF1B2740),
    surfaceMuted: Color(0xFF1E293B),
    inputFill: Color(0xFF0F172A),
    border: Color(0xFF28354D),
    cardGradientStart: Color(0xFF1A253B),
    cardGradientEnd: Color(0xFF121A2C),
    topHighlightShadow: Color(0x453B4E73),
    bottomDepthShadow: Color(0xC0020617),
    recessedTintNeutral: Color(0xFF0E1525),
    recessedShadowNeutral: Color(0xFF040812),
    recessedTintSuccess: Color(0xFF0D241C),
    recessedShadowSuccess: Color(0xFF05130E),
    recessedTintWarning: Color(0xFF231B0B),
    recessedShadowWarning: Color(0xFF100B03),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    primarySoftBg: Color(0xFF1E3A8A),
    primaryOnSoft: Color(0xFF93C5FD),
    successSoftBg: Color(0xFF064E3B),
    successOnSoft: Color(0xFF6EE7B7),
    warningSoftBg: Color(0xFF451A03),
    warningOnSoft: Color(0xFFFCD34D),
    dangerSoftBg: Color(0xFF450A0A),
    dangerOnSoft: Color(0xFFFCA5A5),
    roomTagBg: Color(0xFF312E81),
    roomTagText: Color(0xFFC7D2FE),
  );

  @override
  AppThemePalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceMuted,
    Color? inputFill,
    Color? border,
    Color? cardGradientStart,
    Color? cardGradientEnd,
    Color? topHighlightShadow,
    Color? bottomDepthShadow,
    Color? recessedTintNeutral,
    Color? recessedShadowNeutral,
    Color? recessedTintSuccess,
    Color? recessedShadowSuccess,
    Color? recessedTintWarning,
    Color? recessedShadowWarning,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primarySoftBg,
    Color? primaryOnSoft,
    Color? successSoftBg,
    Color? successOnSoft,
    Color? warningSoftBg,
    Color? warningOnSoft,
    Color? dangerSoftBg,
    Color? dangerOnSoft,
    Color? roomTagBg,
    Color? roomTagText,
  }) {
    return AppThemePalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      inputFill: inputFill ?? this.inputFill,
      border: border ?? this.border,
      cardGradientStart: cardGradientStart ?? this.cardGradientStart,
      cardGradientEnd: cardGradientEnd ?? this.cardGradientEnd,
      topHighlightShadow: topHighlightShadow ?? this.topHighlightShadow,
      bottomDepthShadow: bottomDepthShadow ?? this.bottomDepthShadow,
      recessedTintNeutral: recessedTintNeutral ?? this.recessedTintNeutral,
      recessedShadowNeutral:
          recessedShadowNeutral ?? this.recessedShadowNeutral,
      recessedTintSuccess: recessedTintSuccess ?? this.recessedTintSuccess,
      recessedShadowSuccess:
          recessedShadowSuccess ?? this.recessedShadowSuccess,
      recessedTintWarning: recessedTintWarning ?? this.recessedTintWarning,
      recessedShadowWarning:
          recessedShadowWarning ?? this.recessedShadowWarning,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primarySoftBg: primarySoftBg ?? this.primarySoftBg,
      primaryOnSoft: primaryOnSoft ?? this.primaryOnSoft,
      successSoftBg: successSoftBg ?? this.successSoftBg,
      successOnSoft: successOnSoft ?? this.successOnSoft,
      warningSoftBg: warningSoftBg ?? this.warningSoftBg,
      warningOnSoft: warningOnSoft ?? this.warningOnSoft,
      dangerSoftBg: dangerSoftBg ?? this.dangerSoftBg,
      dangerOnSoft: dangerOnSoft ?? this.dangerOnSoft,
      roomTagBg: roomTagBg ?? this.roomTagBg,
      roomTagText: roomTagText ?? this.roomTagText,
    );
  }

  @override
  AppThemePalette lerp(ThemeExtension<AppThemePalette>? other, double t) {
    if (other is! AppThemePalette) return this;
    return AppThemePalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      border: Color.lerp(border, other.border, t)!,
      cardGradientStart:
          Color.lerp(cardGradientStart, other.cardGradientStart, t)!,
      cardGradientEnd: Color.lerp(cardGradientEnd, other.cardGradientEnd, t)!,
      topHighlightShadow:
          Color.lerp(topHighlightShadow, other.topHighlightShadow, t)!,
      bottomDepthShadow:
          Color.lerp(bottomDepthShadow, other.bottomDepthShadow, t)!,
      recessedTintNeutral:
          Color.lerp(recessedTintNeutral, other.recessedTintNeutral, t)!,
      recessedShadowNeutral:
          Color.lerp(recessedShadowNeutral, other.recessedShadowNeutral, t)!,
      recessedTintSuccess:
          Color.lerp(recessedTintSuccess, other.recessedTintSuccess, t)!,
      recessedShadowSuccess:
          Color.lerp(recessedShadowSuccess, other.recessedShadowSuccess, t)!,
      recessedTintWarning:
          Color.lerp(recessedTintWarning, other.recessedTintWarning, t)!,
      recessedShadowWarning:
          Color.lerp(recessedShadowWarning, other.recessedShadowWarning, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primarySoftBg: Color.lerp(primarySoftBg, other.primarySoftBg, t)!,
      primaryOnSoft: Color.lerp(primaryOnSoft, other.primaryOnSoft, t)!,
      successSoftBg: Color.lerp(successSoftBg, other.successSoftBg, t)!,
      successOnSoft: Color.lerp(successOnSoft, other.successOnSoft, t)!,
      warningSoftBg: Color.lerp(warningSoftBg, other.warningSoftBg, t)!,
      warningOnSoft: Color.lerp(warningOnSoft, other.warningOnSoft, t)!,
      dangerSoftBg: Color.lerp(dangerSoftBg, other.dangerSoftBg, t)!,
      dangerOnSoft: Color.lerp(dangerOnSoft, other.dangerOnSoft, t)!,
      roomTagBg: Color.lerp(roomTagBg, other.roomTagBg, t)!,
      roomTagText: Color.lerp(roomTagText, other.roomTagText, t)!,
    );
  }
}

extension AppThemeContextX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  AppThemePalette get palette =>
      Theme.of(this).extension<AppThemePalette>() ??
      (isDark ? AppThemePalette.dark : AppThemePalette.light);
}
