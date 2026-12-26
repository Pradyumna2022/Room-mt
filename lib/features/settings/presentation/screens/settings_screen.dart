import 'dart:math' as math;
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/localization/app_language.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/core/theme/bloc/theme_bloc.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_event.dart';
import 'package:rentmt/features/auth/presentation/screens/login_screen.dart';
import 'package:rentmt/features/auth/presentation/widgets/emotional_logout_dialog.dart';
import 'package:rentmt/features/business/data/models/business_type.dart';
import 'package:rentmt/features/business/presentation/bloc/business_bloc.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  Color _secondaryAccent(BusinessType type) {
    switch (type) {
      case BusinessType.roomPg:
        return const Color(0xFF06B6D4);
      case BusinessType.gym:
        return const Color(0xFFF59E0B);
      case BusinessType.library:
        return const Color(0xFFEC4899);
      case BusinessType.labour:
        return const Color(0xFF10B981);
      case BusinessType.hotel:
        return const Color(0xFF0EA5E9);
    }
  }

  String _businessTitle(BuildContext context, BusinessType type) {
    final l10n = context.l10n;
    switch (type) {
      case BusinessType.roomPg:
        return l10n.businessRoomPgTitle;
      case BusinessType.gym:
        return l10n.businessGymTitle;
      case BusinessType.library:
        return l10n.businessLibraryTitle;
      case BusinessType.labour:
        return l10n.businessLabourTitle;
      case BusinessType.hotel:
        return l10n.businessHotelTitle;
    }
  }

  String _businessDesc(BuildContext context, BusinessType type) {
    final l10n = context.l10n;
    switch (type) {
      case BusinessType.roomPg:
        return l10n.businessRoomPgDesc;
      case BusinessType.gym:
        return l10n.businessGymDesc;
      case BusinessType.library:
        return l10n.businessLibraryDesc;
      case BusinessType.labour:
        return l10n.businessLabourDesc;
      case BusinessType.hotel:
        return l10n.businessHotelDesc;
    }
  }

  void _confirmLogout(BuildContext context) {
    HapticFeedback.mediumImpact();
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Logout Dialog',
      barrierColor: const Color(0xFF0F172A).withValues(alpha: 0.42),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (ctx, anim1, anim2) => EmotionalLogoutDialog(
        onConfirmLogout: () {
          context.read<AuthBloc>().add(SignOutRequested());
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
        },
      ),
      transitionBuilder: (ctx, anim1, anim2, child) {
        return FadeTransition(opacity: anim1, child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final isDark = context.isDark;
    final user = FirebaseAuth.instance.currentUser;
    final displayName =
        (user?.displayName != null && user!.displayName!.isNotEmpty)
            ? user.displayName!
            : 'ManageX User';
    final email = user?.email ?? '';

    final businessState = context.watch<BusinessBloc>().state;
    final businessType = businessState is BusinessSelected
        ? businessState.type
        : BusinessType.roomPg;
    final primary = businessType.accentColor;
    final secondary = _secondaryAccent(businessType);

    final currentLang = context.watch<LanguageBloc>().state.language;

    return Scaffold(
      backgroundColor: p.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(76),
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(26),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.40 : 0.07),
                  blurRadius: 20,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(26),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      color: isDark
                          ? const Color(0xFF0F172A).withValues(alpha: 0.92)
                          : Colors.white.withValues(alpha: 0.94),
                    ),
                  ),
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _ambientController,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _SettingsAuroraPainter(
                            progress: _ambientController.value,
                            primary: primary,
                            secondary: secondary,
                            isDark: isDark,
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned.fill(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: const SizedBox.expand(),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 1.5,
                    child: AnimatedBuilder(
                      animation: _ambientController,
                      builder: (context, _) {
                        final shift = (_ambientController.value * 2) - 1;
                        return Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(shift - 0.8, 0),
                              end: Alignment(shift + 0.8, 0),
                              colors: [
                                primary.withValues(alpha: isDark ? 0.14 : 0.08),
                                secondary.withValues(alpha: isDark ? 0.85 : 0.65),
                                primary.withValues(alpha: isDark ? 0.85 : 0.65),
                                primary.withValues(alpha: isDark ? 0.14 : 0.08),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      child: Row(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              Navigator.pop(context);
                            },
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.10)
                                    : Colors.white.withValues(alpha: 0.90),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.16)
                                      : p.border,
                                ),
                              ),
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 18,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            l10n.settingsTitle,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: p.textPrimary,
                              letterSpacing: -0.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
        children: [
          // 1. Hero Profile + Active Business Glass Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        const Color(0xFF1A253B),
                        primary.withValues(alpha: 0.16),
                      ]
                    : [
                        Colors.white,
                        primary.withValues(alpha: 0.06),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark
                    ? primary.withValues(alpha: 0.35)
                    : primary.withValues(alpha: 0.18),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: primary.withValues(alpha: isDark ? 0.22 : 0.10),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    // Rotating Iridescent Squircle Avatar
                    AnimatedBuilder(
                      animation: _ambientController,
                      builder: (context, child) {
                        return Container(
                          width: 58,
                          height: 58,
                          padding: const EdgeInsets.all(2.6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: SweepGradient(
                              transform: GradientRotation(
                                _ambientController.value * 2 * math.pi,
                              ),
                              colors: [
                                primary,
                                secondary,
                                isDark
                                    ? Colors.white.withValues(alpha: 0.7)
                                    : Colors.white,
                                primary,
                              ],
                            ),
                          ),
                          child: child,
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(17),
                        child: user?.photoURL != null
                            ? Image.network(
                                user!.photoURL!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    _avatarFallback(displayName, primary, secondary),
                              )
                            : _avatarFallback(displayName, primary, secondary),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: TextStyle(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w900,
                              color: p.textPrimary,
                              letterSpacing: -0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (email.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              email,
                              style: TextStyle(
                                fontSize: 12.2,
                                color: p.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(
                  height: 1,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.10)
                      : p.border,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primary, secondary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: primary.withValues(alpha: 0.30),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        businessType.icon,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.activeBusinessLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: p.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _businessTitle(context, businessType),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: p.textPrimary,
                            ),
                          ),
                          Text(
                            _businessDesc(context, businessType),
                            style: TextStyle(
                              fontSize: 11,
                              color: p.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primary, secondary],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: primary.withValues(alpha: 0.30),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        Navigator.pop(context);
                        context
                            .read<BusinessBloc>()
                            .add(OpenBusinessSwitcherEvent());
                      },
                      icon: const Icon(Icons.swap_horiz_rounded, size: 20),
                      label: Text(
                        l10n.changeBusinessBtn,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 2. Language Section (3-Column Pill Cards)
          _buildSectionHeader(p, Icons.translate_rounded, l10n.sectionLanguage),
          const SizedBox(height: 10),
          Row(
            children: AppLanguage.values.map((lang) {
              final selected = currentLang == lang;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: lang == AppLanguage.values.last ? 0 : 8,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      context
                          .read<LanguageBloc>()
                          .add(ChangeLanguageEvent(lang));
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: selected
                            ? LinearGradient(
                                colors: [primary, secondary],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: selected ? null : p.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected
                              ? Colors.transparent
                              : p.border,
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: selected
                                ? primary.withValues(alpha: 0.30)
                                : Colors.black.withValues(
                                    alpha: isDark ? 0.22 : 0.04,
                                  ),
                            blurRadius: selected ? 12 : 6,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            lang.shortCode,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: selected ? Colors.white : primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            lang.nativeName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.2,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: selected ? Colors.white : p.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),

          // 3. Appearance (Theme) Section with Mini Visual Preview
          _buildSectionHeader(p, Icons.palette_outlined, l10n.sectionAppearance),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildThemePreviewCard(
                  p: p,
                  isDark: isDark,
                  accent: primary,
                  label: l10n.lightModeLabel,
                  icon: Icons.light_mode_rounded,
                  cardIsDark: false,
                  selected: !isDark,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    context
                        .read<ThemeBloc>()
                        .add(const ChangeThemeEvent(ThemeMode.light));
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildThemePreviewCard(
                  p: p,
                  isDark: isDark,
                  accent: primary,
                  label: l10n.darkModeLabel,
                  icon: Icons.dark_mode_rounded,
                  cardIsDark: true,
                  selected: isDark,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    context
                        .read<ThemeBloc>()
                        .add(const ChangeThemeEvent(ThemeMode.dark));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),

          // 4. Premium Tactile Logout Button
          _PremiumLogoutButton(
            label: l10n.logout,
            isDark: isDark,
            onTap: () => _confirmLogout(context),
          ),
        ],
      ),
    );
  }

  Widget _avatarFallback(String name, Color primary, Color secondary) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : 'R',
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: Colors.white,
          fontSize: 22,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    AppThemePalette p,
    IconData icon,
    String title,
  ) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        children: [
          Icon(icon, size: 15, color: p.textSecondary),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: p.textSecondary,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemePreviewCard({
    required AppThemePalette p,
    required bool isDark,
    required Color accent,
    required String label,
    required IconData icon,
    required bool cardIsDark,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final previewBg =
        cardIsDark ? const Color(0xFF0B1120) : const Color(0xFFEEF2F9);
    final previewBar =
        cardIsDark ? const Color(0xFF1E293B) : Colors.white;
    final previewLine =
        cardIsDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? accent : p.border,
            width: selected ? 2.0 : 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? accent.withValues(alpha: isDark ? 0.28 : 0.16)
                  : Colors.black.withValues(alpha: isDark ? 0.20 : 0.04),
              blurRadius: selected ? 14 : 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Mini UI preview box
            Container(
              height: 54,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: previewBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: previewLine.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 12,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: previewBar,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Container(
                          height: 7,
                          decoration: BoxDecoration(
                            color: previewLine,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? accent : p.textSecondary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.8,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: selected ? p.textPrimary : p.textSecondary,
                    ),
                  ),
                ),
                if (selected) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.check_circle_rounded, size: 15, color: accent),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumLogoutButton extends StatefulWidget {
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  const _PremiumLogoutButton({
    required this.label,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_PremiumLogoutButton> createState() => _PremiumLogoutButtonState();
}

class _PremiumLogoutButtonState extends State<_PremiumLogoutButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    const rose = Color(0xFFE11D48);
    const coral = Color(0xFFFB7185);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: isDark
                  ? [
                      rose.withValues(alpha: 0.24),
                      const Color(0xFF2D1219),
                    ]
                  : [
                      const Color(0xFFFFF1F2),
                      const Color(0xFFFFE4E6),
                    ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: isDark
                  ? coral.withValues(alpha: 0.42)
                  : rose.withValues(alpha: 0.28),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: rose.withValues(alpha: _pressed ? 0.14 : (isDark ? 0.26 : 0.14)),
                blurRadius: _pressed ? 8 : 16,
                offset: Offset(0, _pressed ? 2 : 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [rose, coral],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: rose.withValues(alpha: 0.36),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.power_settings_new_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? const Color(0xFFFDA4AF) : const Color(0xFFBE123C),
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.white.withValues(alpha: 0.75),
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: isDark ? const Color(0xFFFDA4AF) : const Color(0xFFBE123C),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsAuroraPainter extends CustomPainter {
  final double progress;
  final Color primary;
  final Color secondary;
  final bool isDark;

  const _SettingsAuroraPainter({
    required this.progress,
    required this.primary,
    required this.secondary,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * 2 * math.pi;
    canvas.drawCircle(
      Offset(
        size.width * (0.15 + 0.08 * math.sin(angle)),
        size.height * (0.5 + 0.15 * math.cos(angle)),
      ),
      size.height * 0.9,
      Paint()
        ..color = primary.withValues(alpha: isDark ? 0.24 : 0.13)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 32),
    );
    canvas.drawCircle(
      Offset(
        size.width * (0.86 + 0.06 * math.cos(angle)),
        size.height * (0.45 + 0.16 * math.sin(angle)),
      ),
      size.height * 0.85,
      Paint()
        ..color = secondary.withValues(alpha: isDark ? 0.22 : 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );
  }

  @override
  bool shouldRepaint(covariant _SettingsAuroraPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary ||
      oldDelegate.isDark != isDark;
}
