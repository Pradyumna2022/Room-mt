import 'dart:math' as math;
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/features/access/presentation/widgets/access_gate.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_event.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_state.dart';
import 'package:rentmt/features/business/data/repositories/business_repository.dart';
import 'package:rentmt/features/onboarding/presentation/screens/language_onboarding_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _masterController;
  late final AnimationController _floatController;
  late final AnimationController _sweepController;

  // Act 1: Blueprint stroke draw + Liquid Glass Icon Reveal
  late final Animation<double> _blueprintDraw;
  late final Animation<double> _blueprintFadeOut;
  late final Animation<double> _iconScale;
  late final Animation<double> _iconOpacity;

  // Act 2: Masked Kinetic Title + Tagline
  late final Animation<Offset> _titleMaskSlide;
  late final Animation<double> _titleFade;
  late final Animation<double> _taglineFade;

  // Act 3: Staggered Glassmorphic Feature Pills
  late final Animation<double> _pill1Anim;
  late final Animation<double> _pill2Anim;
  late final Animation<double> _pill3Anim;

  // Portal Exit Zoom
  late final Animation<double> _exitScale;
  late final Animation<double> _exitFade;

  @override
  void initState() {
    super.initState();

    _masterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    _blueprintDraw = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.0, 0.34, curve: Curves.easeInOutCubic),
    );

    _blueprintFadeOut = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.28, 0.44, curve: Curves.easeOut),
    );

    _iconScale = Tween<double>(begin: 0.45, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.22, 0.54, curve: Curves.elasticOut),
      ),
    );

    _iconOpacity = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.22, 0.40, curve: Curves.easeIn),
    );

    _titleMaskSlide = Tween<Offset>(
      begin: const Offset(0, 1.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.36, 0.58, curve: Curves.easeOutQuart),
      ),
    );

    _titleFade = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.36, 0.54, curve: Curves.easeOut),
    );

    _taglineFade = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.48, 0.68, curve: Curves.easeOut),
    );

    _pill1Anim = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.50, 0.72, curve: Curves.easeOutBack),
    );
    _pill2Anim = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.58, 0.80, curve: Curves.easeOutBack),
    );
    _pill3Anim = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.66, 0.88, curve: Curves.easeOutBack),
    );

    _exitScale = Tween<double>(begin: 1.0, end: 1.18).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.90, 1.0, curve: Curves.easeInCubic),
      ),
    );
    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.90, 1.0, curve: Curves.easeIn),
      ),
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();

    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _masterController.forward();
    Future.delayed(const Duration(milliseconds: 950), () {
      if (mounted) _sweepController.repeat(period: const Duration(milliseconds: 2200));
    });

    _masterController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _navigateNext();
      }
    });
  }

  Future<void> _navigateNext() async {
    final authBloc = context.read<AuthBloc>();
    final authState = authBloc.state;
    final currentUser = FirebaseAuth.instance.currentUser;

    final bool isLoggedIn = authState is Authenticated ||
        ((authState is AuthInitial || authState is AuthLoading) &&
            currentUser != null);

    if (isLoggedIn && authState is! Authenticated && currentUser != null) {
      authBloc.add(AuthUserChanged(currentUser));
    }

    final Widget destination;
    if (isLoggedIn) {
      destination = const AccessGate();
    } else {
      final onboardingDone = await BusinessRepository.isOnboardingDone();
      destination = onboardingDone
          ? const LoginScreen()
          : const LanguageOnboardingScreen();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 520),
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _masterController.dispose();
    _floatController.dispose();
    _sweepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: const Color(0xFF04091A),
      body: AnimatedBuilder(
        animation: Listenable.merge([_masterController, _floatController]),
        builder: (context, _) {
          final floatVal = _floatController.value * 2 * math.pi;

          return Opacity(
            opacity: _exitFade.value,
            child: Transform.scale(
              scale: _exitScale.value,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // 1. Dynamic Moving Aurora Mesh Blobs (Modern Fintech/Spatial Look)
                  _AuroraBackground(phase: floatVal),

                  // 2. Subtle Perspective Architectural Grid Overlay
                  CustomPaint(
                    painter: _ArchitecturalGridPainter(
                      opacity: 0.08 + 0.04 * math.sin(floatVal),
                    ),
                  ),

                  // 3. Main Foreground Stage
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      child: Column(
                        children: [
                          const Spacer(flex: 2),

                          // Centerpiece: Blueprint Draw -> Glassmorphic 3D Levitating Card
                          SizedBox(
                            width: 220,
                            height: 200,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Soft Radial Aura Behind Centerpiece
                                Container(
                                  width: 170,
                                  height: 170,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        const Color(0xFF3B82F6).withValues(alpha: 0.35),
                                        const Color(0xFFF59E0B).withValues(alpha: 0.14),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),

                                // Act 1: Animated Golden Architectural House Stroke Drawing
                                if (_blueprintFadeOut.value < 1.0)
                                  Opacity(
                                    opacity: (1.0 - _blueprintFadeOut.value).clamp(0.0, 1.0),
                                    child: CustomPaint(
                                      size: const Size(140, 140),
                                      painter: _BlueprintHousePainter(
                                        progress: _blueprintDraw.value,
                                      ),
                                    ),
                                  ),

                                // Act 1b -> Act 3: Levitating Frosted Glass Card with RoomP Icon
                                Opacity(
                                  opacity: _iconOpacity.value,
                                  child: Transform.translate(
                                    offset: Offset(0, math.sin(floatVal) * 6),
                                    child: Transform.scale(
                                      scale: _iconScale.value,
                                      child: Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(36),
                                          color: Colors.white.withValues(alpha: 0.08),
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.24),
                                            width: 1.5,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF2563EB)
                                                  .withValues(alpha: 0.45),
                                              blurRadius: 40,
                                              offset: const Offset(0, 14),
                                            ),
                                          ],
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(28),
                                          child: SizedBox(
                                            width: 112,
                                            height: 112,
                                            child: Stack(
                                              fit: StackFit.expand,
                                              children: [
                                                Image.asset(
                                                  'assets/images/app_icon.jpg',
                                                  fit: BoxFit.cover,
                                                ),
                                                // Specular Sweep Highlight
                                                AnimatedBuilder(
                                                  animation: _sweepController,
                                                  builder: (context, _) {
                                                    if (!_sweepController.isAnimating) {
                                                      return const SizedBox.shrink();
                                                    }
                                                    return Transform.translate(
                                                      offset: Offset(
                                                        -150 + (_sweepController.value * 300),
                                                        0,
                                                      ),
                                                      child: Transform.rotate(
                                                        angle: 0.45,
                                                        child: Container(
                                                          width: 38,
                                                          decoration: BoxDecoration(
                                                            gradient: LinearGradient(
                                                              colors: [
                                                                Colors.white
                                                                    .withValues(alpha: 0.0),
                                                                const Color(0xFFFEF08A)
                                                                    .withValues(alpha: 0.5),
                                                                Colors.white
                                                                    .withValues(alpha: 0.0),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Kinetic Clipped Wordmark Reveal
                          ClipRect(
                            child: SlideTransition(
                              position: _titleMaskSlide,
                              child: Opacity(
                                opacity: _titleFade.value,
                                child: ShaderMask(
                                  shaderCallback: (bounds) => const LinearGradient(
                                    colors: [
                                      Color(0xFFFFFFFF),
                                      Color(0xFFFDE68A),
                                      Color(0xFF93C5FD),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ).createShader(bounds),
                                  child: const Text(
                                    'ManageX',
                                    style: TextStyle(
                                      fontSize: 44,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: 1.5,
                                      height: 1.05,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Tagline
                          Opacity(
                            opacity: _taglineFade.value,
                            child: Text(
                              l10n.splashTagline,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFFCBD5E1),
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Floating Glassmorphic Micro-KPI Pills (Staggered Pop + Float)
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _buildGlassPill(
                                anim: _pill1Anim,
                                floatOffset: math.sin(floatVal) * 3,
                                icon: Icons.meeting_room_rounded,
                                label: l10n.splashPillRooms,
                                accent: const Color(0xFF60A5FA),
                              ),
                              _buildGlassPill(
                                anim: _pill2Anim,
                                floatOffset: math.cos(floatVal) * 3,
                                icon: Icons.currency_rupee_rounded,
                                label: l10n.splashPillPaidDue,
                                accent: const Color(0xFF34D399),
                              ),
                              _buildGlassPill(
                                anim: _pill3Anim,
                                floatOffset: math.sin(floatVal + 1.5) * 3,
                                icon: Icons.notifications_active_rounded,
                                label: l10n.splashPillAlert,
                                accent: const Color(0xFFFBBF24),
                              ),
                            ],
                          ),

                          const Spacer(flex: 2),

                          // Minimalist Animated Pulse Tag at Bottom (No generic spinner!)
                          Opacity(
                            opacity: _taglineFade.value,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _PulsingDot(phase: floatVal),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.splashOpening,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.65),
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGlassPill({
    required Animation<double> anim,
    required double floatOffset,
    required IconData icon,
    required String label,
    required Color accent,
  }) {
    final scale = anim.value.clamp(0.0, 1.15);
    final opacity = anim.value.clamp(0.0, 1.0);
    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(0, floatOffset),
        child: Transform.scale(
          scale: scale,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.45),
                    width: 1.1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 15, color: accent),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Smoothly moving multi-orb aurora background
class _AuroraBackground extends StatelessWidget {
  final double phase;
  const _AuroraBackground({required this.phase});

  @override
  Widget build(BuildContext context) {
    final dx1 = math.cos(phase) * 45;
    final dy1 = math.sin(phase) * 35;
    final dx2 = math.sin(phase * 0.8) * 50;
    final dy2 = math.cos(phase * 0.8) * 40;

    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF04091A), Color(0xFF0B1C47), Color(0xFF050B20)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Positioned(
          top: -70 + dy1,
          left: -50 + dx1,
          child: _GlowBlob(
            size: 300,
            color: const Color(0xFF2563EB).withValues(alpha: 0.35),
          ),
        ),
        Positioned(
          bottom: -80 + dy2,
          right: -60 + dx2,
          child: _GlowBlob(
            size: 320,
            color: const Color(0xFFF59E0B).withValues(alpha: 0.22),
          ),
        ),
        Positioned(
          top: 240 - dy1,
          right: -80 - dx1,
          child: _GlowBlob(
            size: 230,
            color: const Color(0xFF10B981).withValues(alpha: 0.16),
          ),
        ),
      ],
    );
  }
}

class _GlowBlob extends StatelessWidget {
  final double size;
  final Color color;
  const _GlowBlob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, Colors.transparent],
        ),
      ),
    );
  }
}

/// Subtle architectural dot/line grid in the background
class _ArchitecturalGridPainter extends CustomPainter {
  final double opacity;
  const _ArchitecturalGridPainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF93C5FD).withValues(alpha: opacity)
      ..strokeWidth = 0.7;

    const step = 36.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArchitecturalGridPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}

/// Draws a glowing golden architectural house + window path progressively
class _BlueprintHousePainter extends CustomPainter {
  final double progress;
  const _BlueprintHousePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final w = size.width;
    final h = size.height;

    final housePath = Path()
      ..moveTo(w * 0.15, h * 0.50)
      ..lineTo(w * 0.50, h * 0.16)
      ..lineTo(w * 0.85, h * 0.50)
      ..lineTo(w * 0.76, h * 0.50)
      ..lineTo(w * 0.76, h * 0.84)
      ..lineTo(w * 0.24, h * 0.84)
      ..lineTo(w * 0.24, h * 0.50)
      ..close();

    final windowRect = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.50, h * 0.56), width: 28, height: 28),
        const Radius.circular(4),
      ));

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFFFBBF24);

    for (final metric in housePath.computeMetrics()) {
      final extract = metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0));
      canvas.drawPath(extract, paint);
    }
    if (progress > 0.4) {
      final winProgress = ((progress - 0.4) / 0.6).clamp(0.0, 1.0);
      paint.color = const Color(0xFF93C5FD);
      for (final metric in windowRect.computeMetrics()) {
        final extract = metric.extractPath(0, metric.length * winProgress);
        canvas.drawPath(extract, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BlueprintHousePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _PulsingDot extends StatelessWidget {
  final double phase;
  const _PulsingDot({required this.phase});

  @override
  Widget build(BuildContext context) {
    final pulse = (math.sin(phase * 2) + 1) / 2;
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.lerp(
          const Color(0xFF34D399),
          const Color(0xFFFBBF24),
          pulse,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF34D399).withValues(alpha: 0.4 + pulse * 0.4),
            blurRadius: 8 + pulse * 4,
          ),
        ],
      ),
    );
  }
}
