import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/features/business/data/models/business_type.dart';

/// Flagship frosted-glass AppBar with:
/// - Ambient drifting aurora mesh glow behind BackdropFilter
/// - Slow-rotating iridescent SweepGradient ring around squircle avatar
/// - Breathing radar-pulse live online/offline status dot
/// - Tactile glass role/business switcher capsule
/// - Mechanical rotating-gear frosted Settings button
/// - Subtle sweeping bottom horizon light beam
class PremiumDashboardAppBar extends StatefulWidget
    implements PreferredSizeWidget {
  final String greetingText;
  final String firstName;
  final String? photoUrl;
  final bool isOnline;
  final BusinessType businessType;
  final String roleLabel;
  final String switchBusinessTooltip;
  final String settingsTooltip;
  final VoidCallback onSwitchBusiness;
  final VoidCallback onOpenSettings;

  const PremiumDashboardAppBar({
    super.key,
    required this.greetingText,
    required this.firstName,
    required this.photoUrl,
    required this.isOnline,
    required this.businessType,
    required this.roleLabel,
    required this.switchBusinessTooltip,
    required this.settingsTooltip,
    required this.onSwitchBusiness,
    required this.onOpenSettings,
  });

  @override
  Size get preferredSize => const Size.fromHeight(92);

  @override
  State<PremiumDashboardAppBar> createState() => _PremiumDashboardAppBarState();
}

class _PremiumDashboardAppBarState extends State<PremiumDashboardAppBar>
    with TickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final AnimationController _pulseController;
  late final AnimationController _gearController;

  bool _rolePressed = false;
  bool _settingsPressed = false;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..repeat();

    _gearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
  }

  @override
  void dispose() {
    _ambientController.dispose();
    _pulseController.dispose();
    _gearController.dispose();
    super.dispose();
  }

  Future<void> _handleSettingsTap() async {
    HapticFeedback.lightImpact();
    _gearController.forward(from: 0);
    await Future.delayed(const Duration(milliseconds: 90));
    if (mounted) widget.onOpenSettings();
  }

  void _handleRoleTap() {
    HapticFeedback.selectionClick();
    widget.onSwitchBusiness();
  }

  Color _secondaryAccent(BusinessType type) {
    switch (type) {
      case BusinessType.roomPg:
        return const Color(0xFF06B6D4); // Cyan
      case BusinessType.gym:
        return const Color(0xFFF59E0B); // Amber
      case BusinessType.library:
        return const Color(0xFFEC4899); // Pink
      case BusinessType.labour:
        return const Color(0xFF10B981); // Emerald
      case BusinessType.hotel:
        return const Color(0xFF0EA5E9); // Sky Blue
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = context.isDark;
    final primary = widget.businessType.accentColor;
    final secondary = _secondaryAccent(widget.businessType);
    final statusColor = widget.isOnline ? AppColors.success : AppColors.warning;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(28),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.08),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: primary.withValues(alpha: isDark ? 0.16 : 0.08),
              blurRadius: 18,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(28),
          ),
          child: Stack(
            children: [
              // 1. Base frosted glass surface
              Positioned.fill(
                child: Container(
                  color: isDark
                      ? const Color(0xFF0F172A).withValues(alpha: 0.90)
                      : Colors.white.withValues(alpha: 0.92),
                ),
              ),

              // 2. Drifting Aurora Mesh Orbs
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _ambientController,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _AuroraMeshPainter(
                        progress: _ambientController.value,
                        primary: primary,
                        secondary: secondary,
                        isDark: isDark,
                      ),
                    );
                  },
                ),
              ),

              // 3. Soft Glass Blur Layer
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [
                                Colors.white.withValues(alpha: 0.06),
                                Colors.white.withValues(alpha: 0.01),
                              ]
                            : [
                                Colors.white.withValues(alpha: 0.55),
                                Colors.white.withValues(alpha: 0.25),
                              ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
              ),

              // 4. Sweeping Bottom Horizon Light Beam
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 1.6,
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
                            primary.withValues(alpha: isDark ? 0.90 : 0.70),
                            primary.withValues(alpha: isDark ? 0.14 : 0.08),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // 5. Foreground Content
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Row(
                    children: [
                      // Rotating Iridescent Squircle Avatar + Pulsing Online Radar Dot
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AnimatedBuilder(
                            animation: _ambientController,
                            builder: (context, child) {
                              return Container(
                                width: 54,
                                height: 54,
                                padding: const EdgeInsets.all(2.6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(19),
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
                                  boxShadow: [
                                    BoxShadow(
                                      color: primary.withValues(
                                        alpha: isDark ? 0.36 : 0.24,
                                      ),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: child,
                              );
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: widget.photoUrl != null
                                  ? Image.network(
                                      widget.photoUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          _buildAvatarFallback(
                                        primary,
                                        secondary,
                                      ),
                                    )
                                  : _buildAvatarFallback(primary, secondary),
                            ),
                          ),
                          // Breathing Radar Pulse Online Dot
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: AnimatedBuilder(
                                animation: _pulseController,
                                builder: (context, _) {
                                  final t = _pulseController.value;
                                  return Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Transform.scale(
                                        scale: 0.8 + (t * 0.85),
                                        child: Container(
                                          width: 13,
                                          height: 13,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: statusColor.withValues(
                                              alpha: (1.0 - t) * 0.55,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: 13,
                                        height: 13,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: statusColor,
                                          border: Border.all(
                                            color: isDark
                                                ? const Color(0xFF0F172A)
                                                : Colors.white,
                                            width: 2.2,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 13),

                      // User Name + Floating Glass Business Switcher Pill
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.greetingText,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 19,
                                color: p.textPrimary,
                                letterSpacing: -0.4,
                                height: 1.1,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Tooltip(
                              message: widget.switchBusinessTooltip,
                              child: GestureDetector(
                                onTapDown: (_) =>
                                    setState(() => _rolePressed = true),
                                onTapUp: (_) {
                                  setState(() => _rolePressed = false);
                                  _handleRoleTap();
                                },
                                onTapCancel: () =>
                                    setState(() => _rolePressed = false),
                                child: AnimatedScale(
                                  scale: _rolePressed ? 0.94 : 1.0,
                                  duration: const Duration(milliseconds: 120),
                                  child: Container(
                                    padding: const EdgeInsets.fromLTRB(
                                      5,
                                      3.5,
                                      9,
                                      3.5,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          primary.withValues(
                                            alpha: isDark ? 0.28 : 0.14,
                                          ),
                                          secondary.withValues(
                                            alpha: isDark ? 0.22 : 0.10,
                                          ),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color: isDark
                                            ? Colors.white.withValues(
                                                alpha: 0.18,
                                              )
                                            : primary.withValues(alpha: 0.28),
                                        width: 1.0,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 20,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              colors: [primary, secondary],
                                            ),
                                          ),
                                          child: Icon(
                                            widget.businessType.icon,
                                            size: 11.5,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            widget.roleLabel,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              color: isDark
                                                  ? Colors.white
                                                  : primary,
                                              letterSpacing: 0.15,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 15,
                                          color: isDark
                                              ? Colors.white70
                                              : primary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Glass Squircle Mechanical-Spin Settings Button
                      Tooltip(
                        message: widget.settingsTooltip,
                        child: GestureDetector(
                          onTapDown: (_) =>
                              setState(() => _settingsPressed = true),
                          onTapUp: (_) {
                            setState(() => _settingsPressed = false);
                            _handleSettingsTap();
                          },
                          onTapCancel: () =>
                              setState(() => _settingsPressed = false),
                          child: AnimatedScale(
                            scale: _settingsPressed ? 0.90 : 1.0,
                            duration: const Duration(milliseconds: 120),
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: LinearGradient(
                                  colors: isDark
                                      ? [
                                          Colors.white.withValues(alpha: 0.14),
                                          Colors.white.withValues(alpha: 0.05),
                                        ]
                                      : [
                                          Colors.white.withValues(alpha: 0.95),
                                          primary.withValues(alpha: 0.07),
                                        ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.18)
                                      : Colors.white,
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: primary.withValues(
                                      alpha: isDark ? 0.25 : 0.14,
                                    ),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: RotationTransition(
                                turns: Tween<double>(begin: 0.0, end: 0.25)
                                    .animate(
                                  CurvedAnimation(
                                    parent: _gearController,
                                    curve: Curves.easeOutBack,
                                  ),
                                ),
                                child: Icon(
                                  Icons.settings_rounded,
                                  size: 22.5,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                          ),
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
    );
  }

  Widget _buildAvatarFallback(Color primary, Color secondary) {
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
        widget.firstName.isNotEmpty
            ? widget.firstName[0].toUpperCase()
            : 'R',
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: Colors.white,
          fontSize: 20,
        ),
      ),
    );
  }
}

class _AuroraMeshPainter extends CustomPainter {
  final double progress;
  final Color primary;
  final Color secondary;
  final bool isDark;

  const _AuroraMeshPainter({
    required this.progress,
    required this.primary,
    required this.secondary,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * 2 * math.pi;

    // Left drifting primary orb
    final leftCenter = Offset(
      size.width * (0.18 + 0.08 * math.sin(angle)),
      size.height * (0.45 + 0.15 * math.cos(angle)),
    );
    canvas.drawCircle(
      leftCenter,
      size.height * 0.95,
      Paint()
        ..color = primary.withValues(alpha: isDark ? 0.26 : 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 36),
    );

    // Right drifting secondary orb
    final rightCenter = Offset(
      size.width * (0.84 + 0.07 * math.cos(angle)),
      size.height * (0.50 + 0.18 * math.sin(angle)),
    );
    canvas.drawCircle(
      rightCenter,
      size.height * 0.85,
      Paint()
        ..color = secondary.withValues(alpha: isDark ? 0.24 : 0.14)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 34),
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraMeshPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary ||
      oldDelegate.isDark != isDark;
}
