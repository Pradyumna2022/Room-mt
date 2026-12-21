import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/core/localization/widgets/language_switcher_button.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/core/theme/widgets/theme_toggle_button.dart';
import 'package:rentmt/features/access/presentation/widgets/access_gate.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_event.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideUp;

  // Continuous 6s animated 3D room construction & management visual
  late final AnimationController _videoSceneController;

  // 2.8-second pure hover spotlight directly on the Google Login button
  late final AnimationController _hoverController;
  bool _isLoginHovered = false;
  bool _isButtonPressed = false;

  // Continuous aura rotation, chevron wave, and tap shockwave
  late final AnimationController _auraController;
  late final AnimationController _tapPulseController;

  // Login success celebration
  late final AnimationController _successController;
  late final Animation<double> _successScale;
  late final Animation<double> _sparkleProgress;

  bool _loginSuccess = false;
  String _loggedInName = '';
  String? _loggedInPhotoUrl;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeIn = CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic));
    _entryController.forward();

    _videoSceneController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _auraController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();

    _tapPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    // Pure 2.8s hover spotlight directly on the Google Login button
    Future.delayed(const Duration(milliseconds: 1700), () {
      if (!mounted || _loginSuccess) return;
      setState(() => _isLoginHovered = true);
      _hoverController.repeat(reverse: true);

      Future.delayed(const Duration(milliseconds: 2800), () {
        if (!mounted) return;
        setState(() => _isLoginHovered = false);
        _hoverController.stop();
        _hoverController.value = 0.0;
      });
    });

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );
    _successScale = CurvedAnimation(
      parent: _successController,
      curve: const Interval(0.0, 0.48, curve: Curves.elasticOut),
    );
    _sparkleProgress = CurvedAnimation(
      parent: _successController,
      curve: const Interval(0.05, 1.0, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _entryController.dispose();
    _videoSceneController.dispose();
    _hoverController.dispose();
    _auraController.dispose();
    _tapPulseController.dispose();
    _successController.dispose();
    super.dispose();
  }

  Future<void> _handleAuthSuccess(Authenticated state) async {
    if (_loginSuccess) return;
    final name = (state.user.displayName != null && state.user.displayName!.isNotEmpty)
        ? state.user.displayName!.split(' ').first
        : context.readL10n.friendFallback;

    setState(() {
      _loginSuccess = true;
      _isLoginHovered = false;
      _loggedInName = name;
      _loggedInPhotoUrl = state.user.photoURL;
    });
    _hoverController.stop();

    await _successController.forward();
    await Future.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 520),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const AccessGate(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
            child: child,
          );
        },
      ),
    );
  }

  void _triggerGoogleLogin() {
    _tapPulseController.forward(from: 0.0);
    context.read<AuthBloc>().add(GoogleSignInRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final isDark = context.isDark;
    return Scaffold(
      backgroundColor: p.background,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Authenticated) {
            _handleAuthSuccess(state);
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.readL10n.loginFailed(state.message)),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                backgroundColor: AppColors.danger,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          final isCompact = isLoading || _loginSuccess;

          return Stack(
            children: [
              // Clean Bright White / Soft-Pastel Ambient Backdrop
              AnimatedBuilder(
                animation: _auraController,
                builder: (context, _) {
                  final phase = _auraController.value * 2 * math.pi;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? const [
                                    Color(0xFF0B1120),
                                    Color(0xFF111827),
                                    Color(0xFF0F172A),
                                  ]
                                : const [
                                    Color(0xFFFFFFFF),
                                    Color(0xFFF1F5F9),
                                    Color(0xFFEFF6FF),
                                  ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                      Positioned(
                        top: -80 + math.sin(phase) * 20,
                        right: -60 + math.cos(phase) * 20,
                        child: Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryLight.withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -90 - math.sin(phase) * 18,
                        left: -60 - math.cos(phase) * 18,
                        child: Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.successBg.withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              // Foreground Content
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, viewportConstraints) {
                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: viewportConstraints.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: FadeTransition(
                            opacity: _fadeIn,
                            child: SlideTransition(
                              position: _slideUp,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 22.0, vertical: 18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    const Spacer(),

                                    // Clean Bright RoomP Header (High-Contrast Slate Typography)
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 58,
                                          height: 58,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(16),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppColors.primary
                                                    .withValues(alpha: 0.20),
                                                blurRadius: 16,
                                                offset: const Offset(0, 6),
                                              ),
                                            ],
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(16),
                                            child: Image.asset(
                                              'assets/images/app_icon.jpg',
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'ManageX',
                                              style: TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.w800,
                                                color: p.textPrimary,
                                                letterSpacing: -0.3,
                                              ),
                                            ),
                                            Text(
                                              l10n.smartRoomManagement,
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                color: p.textSecondary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 24),

                                    // Bright & Crisp Animated 3D Room Construction & Management Scene
                                    _RoomMotionVideoBox(
                                      controller: _videoSceneController,
                                    ),

                                    const Spacer(),

                                    // Clean White Pearl Google Login Button with 4-Color Rotating Aura
                                    Center(
                                      child: SizedBox(
                                        height: 92,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            // Expanding Tap Shockwave Ring
                                            AnimatedBuilder(
                                              animation: _tapPulseController,
                                              builder: (context, _) {
                                                final p = _tapPulseController.value;
                                                if (p <= 0 || p >= 1) {
                                                  return const SizedBox.shrink();
                                                }
                                                return Container(
                                                  width: 70 + (220 * p),
                                                  height: 60 + (28 * p),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(36),
                                                    border: Border.all(
                                                      color: AppColors.primary
                                                          .withValues(
                                                              alpha: (1 - p) * 0.65),
                                                      width: 2.4 * (1 - p),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),

                                            AnimatedBuilder(
                                              animation: Listenable.merge(
                                                  [_hoverController, _auraController]),
                                              builder: (context, _) {
                                                final hoverVal =
                                                    _isLoginHovered && !isCompact
                                                        ? _hoverController.value
                                                        : 0.0;
                                                final pressScale =
                                                    _isButtonPressed && !isCompact
                                                        ? 0.96
                                                        : 1.0;
                                                final hoverScale =
                                                    _isLoginHovered && !isCompact
                                                        ? (1.0 + 0.036 * hoverVal)
                                                        : 1.0;
                                                final finalScale =
                                                    hoverScale * pressScale;
                                                final auraAngle =
                                                    _auraController.value * 2 * math.pi;
                                                final sheenPos =
                                                    ((_auraController.value * 1.45) %
                                                            1.45) -
                                                        0.22;

                                                return Transform.scale(
                                                  scale: finalScale,
                                                  child: AnimatedContainer(
                                                    duration: const Duration(
                                                        milliseconds: 350),
                                                    curve: Curves.easeInOutCubic,
                                                    width: isCompact
                                                        ? 66.0
                                                        : (viewportConstraints.maxWidth -
                                                                44)
                                                            .clamp(230.0, 520.0),
                                                    height: 64.0,
                                                    padding: const EdgeInsets.all(2.4),
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              isCompact ? 32 : 20),
                                                      gradient: _loginSuccess
                                                          ? const LinearGradient(
                                                              colors: [
                                                                Color(0xFF10B981),
                                                                Color(0xFF34D399),
                                                              ],
                                                            )
                                                          : SweepGradient(
                                                              transform:
                                                                  GradientRotation(
                                                                      auraAngle),
                                                              colors: const [
                                                                Color(0xFF4285F4),
                                                                Color(0xFFEA4335),
                                                                Color(0xFFFBBC05),
                                                                Color(0xFF34A853),
                                                                Color(0xFF4285F4),
                                                              ],
                                                            ),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: (_loginSuccess
                                                                  ? AppColors.success
                                                                  : AppColors.primary)
                                                              .withValues(
                                                            alpha: _loginSuccess
                                                                ? 0.35
                                                                : (_isLoginHovered
                                                                    ? 0.24 +
                                                                        (0.14 * hoverVal)
                                                                    : 0.14),
                                                          ),
                                                          blurRadius: _isLoginHovered
                                                              ? 24
                                                              : 16,
                                                          spreadRadius: _isLoginHovered
                                                              ? 2.0
                                                              : 0.0,
                                                          offset: const Offset(0, 6),
                                                        ),
                                                      ],
                                                    ),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              isCompact ? 30 : 18),
                                                      child: Container(
                                                        decoration: BoxDecoration(
                                                          gradient: _loginSuccess
                                                              ? const LinearGradient(
                                                                  colors: [
                                                                    Color(0xFF10B981),
                                                                    Color(0xFF059669),
                                                                  ],
                                                                )
                                                              : LinearGradient(
                                                                  colors: [
                                                                    p.cardGradientStart,
                                                                    p.cardGradientEnd,
                                                                  ],
                                                                  begin: Alignment
                                                                      .topCenter,
                                                                  end: Alignment
                                                                      .bottomCenter,
                                                                ),
                                                        ),
                                                        child: Stack(
                                                          alignment: Alignment.center,
                                                          children: [
                                                            // Soft Blue Diagonal Glass Sheen Sweep
                                                            if (!isCompact)
                                                              Positioned.fill(
                                                                child: IgnorePointer(
                                                                  child:
                                                                      FractionalTranslation(
                                                                    translation: Offset(
                                                                        sheenPos * 2 -
                                                                            1,
                                                                        0),
                                                                    child:
                                                                        Transform.rotate(
                                                                      angle: 0.42,
                                                                      child: Container(
                                                                        width: 48,
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          gradient:
                                                                              LinearGradient(
                                                                            colors: [
                                                                              AppColors
                                                                                  .primaryLight
                                                                                  .withValues(alpha: 0.0),
                                                                              AppColors
                                                                                  .primaryLight
                                                                                  .withValues(alpha: 0.55),
                                                                              AppColors
                                                                                  .primaryLight
                                                                                  .withValues(alpha: 0.0),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),

                                                            Material(
                                                              color: Colors.transparent,
                                                              child: InkWell(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            isCompact
                                                                                ? 30
                                                                                : 18),
                                                                onTapDown: isCompact
                                                                    ? null
                                                                    : (_) => setState(
                                                                        () => _isButtonPressed =
                                                                            true),
                                                                onTapUp: isCompact
                                                                    ? null
                                                                    : (_) => setState(
                                                                        () => _isButtonPressed =
                                                                            false),
                                                                onTapCancel: () {
                                                                  if (_isButtonPressed) {
                                                                    setState(() =>
                                                                        _isButtonPressed =
                                                                            false);
                                                                  }
                                                                },
                                                                onTap: isCompact
                                                                    ? null
                                                                    : _triggerGoogleLogin,
                                                                child: Center(
                                                                  child:
                                                                      AnimatedSwitcher(
                                                                    duration:
                                                                        const Duration(
                                                                            milliseconds:
                                                                                220),
                                                                    child: _loginSuccess
                                                                        ? const Icon(
                                                                            Icons
                                                                                .check_rounded,
                                                                            key: ValueKey(
                                                                                'done'),
                                                                            color: Colors
                                                                                .white,
                                                                            size: 32,
                                                                          )
                                                                        : isLoading
                                                                            ? const SizedBox(
                                                                                key: ValueKey(
                                                                                    'loading'),
                                                                                width:
                                                                                    26,
                                                                                height:
                                                                                    26,
                                                                                child:
                                                                                    CircularProgressIndicator(
                                                                                  strokeWidth:
                                                                                      2.8,
                                                                                  color: AppColors
                                                                                      .primary,
                                                                                ),
                                                                              )
                                                                            : Padding(
                                                                                key: const ValueKey(
                                                                                    'btn'),
                                                                                padding:
                                                                                    const EdgeInsets.symmetric(
                                                                                        horizontal: 14),
                                                                                child:
                                                                                    FittedBox(
                                                                                  fit:
                                                                                      BoxFit.scaleDown,
                                                                                  child:
                                                                                      Row(
                                                                                    mainAxisAlignment:
                                                                                        MainAxisAlignment.center,
                                                                                    children: [
                                                                                      // Orbital 4-Color Halo around Google 'G'
                                                                                      SizedBox(
                                                                                        width: 44,
                                                                                        height: 44,
                                                                                        child: Stack(
                                                                                          alignment: Alignment.center,
                                                                                          children: [
                                                                                            CustomPaint(
                                                                                              size: const Size(44, 44),
                                                                                              painter: _MedallionOrbitPainter(rotation: -auraAngle * 1.3),
                                                                                            ),
                                                                                            Container(
                                                                                              width: 34,
                                                                                              height: 34,
                                                                                              padding: const EdgeInsets.all(7),
                                                                                              decoration: BoxDecoration(
                                                                                                color: Colors.white,
                                                                                                shape: BoxShape.circle,
                                                                                                border: Border.all(color: AppColors.border),
                                                                                              ),
                                                                                              child: const CustomPaint(
                                                                                                painter: _GoogleLogoPainter(),
                                                                                              ),
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      ),
                                                                                      const SizedBox(width: 12),
                                                                                      Column(
                                                                                        mainAxisSize: MainAxisSize.min,
                                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                                        children: [
                                                                                          Text(
                                                                                            l10n.loginWithGoogle,
                                                                                            style: TextStyle(
                                                                                              fontSize: 15.5,
                                                                                              fontWeight: FontWeight.bold,
                                                                                              color: p.textPrimary,
                                                                                              letterSpacing: 0.1,
                                                                                            ),
                                                                                          ),
                                                                                          Text(
                                                                                            l10n.oneClickSecureAccess,
                                                                                            style: TextStyle(
                                                                                              fontSize: 11,
                                                                                              color: p.primaryOnSoft,
                                                                                              fontWeight: FontWeight.w600,
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                      const SizedBox(width: 14),
                                                                                      _TripleWaveChevrons(
                                                                                        progress: _auraController.value,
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
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.verified_user_rounded,
                                            size: 14, color: AppColors.success),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            l10n.loginSafeNote,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: p.textSecondary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Compact Theme & Language Switchers at top-right
              const Positioned(
                top: 8,
                right: 16,
                child: SafeArea(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ThemeToggleButton(darkOverlay: true),
                      SizedBox(width: 8),
                      LanguageSwitcherButton(darkOverlay: true),
                    ],
                  ),
                ),
              ),

              // CLEAN & BRIGHT WHITE Celebration Login Success Popup
              if (_loginSuccess)
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_successController, _auraController]),
                    builder: (context, _) {
                      final bgAlpha =
                          (0.45 * _successController.value).clamp(0.0, 0.45);
                      final checkDraw =
                          ((_successController.value - 0.18) / 0.38).clamp(0.0, 1.0);
                      final launchFill =
                          ((_successController.value - 0.25) / 0.72).clamp(0.0, 1.0);
                      final auraAngle = _auraController.value * 2 * math.pi;

                      return Container(
                        color: const Color(0xFF0F172A).withValues(alpha: bgAlpha),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Full-Screen Vibrant Confetti & Starburst Rays
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _CelebrationSparklesPainter(
                                  progress: _sparkleProgress.value,
                                ),
                              ),
                            ),

                            // Crisp White Card with Rotating Emerald-Blue-Gold Gradient Border
                            ScaleTransition(
                              scale: _successScale,
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 28),
                                constraints: const BoxConstraints(maxWidth: 360),
                                padding: const EdgeInsets.all(2.6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(28),
                                  gradient: SweepGradient(
                                    transform: GradientRotation(auraAngle),
                                    colors: const [
                                      Color(0xFF10B981),
                                      Color(0xFF2563EB),
                                      Color(0xFFF59E0B),
                                      Color(0xFF34D399),
                                      Color(0xFF10B981),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.20),
                                      blurRadius: 30,
                                      offset: const Offset(0, 14),
                                    ),
                                  ],
                                ),
                                child: Container(
                                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                                  decoration: BoxDecoration(
                                    color: p.surface,
                                    borderRadius: BorderRadius.circular(26),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Orbiting Emerald-Blue Ring + User Google Photo + Self-Drawing Checkmark
                                      SizedBox(
                                        width: 98,
                                        height: 98,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Transform.rotate(
                                              angle: auraAngle,
                                              child: Container(
                                                width: 94,
                                                height: 94,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  gradient: SweepGradient(
                                                    colors: [
                                                      AppColors.success
                                                          .withValues(alpha: 0.1),
                                                      AppColors.success,
                                                      AppColors.primary,
                                                      AppColors.warning,
                                                      AppColors.success
                                                          .withValues(alpha: 0.1),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Container(
                                              width: 82,
                                              height: 82,
                                              padding: const EdgeInsets.all(3),
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.white,
                                              ),
                                              child: ClipOval(
                                                child: (_loggedInPhotoUrl != null &&
                                                        _loggedInPhotoUrl!
                                                            .isNotEmpty)
                                                    ? Image.network(
                                                        _loggedInPhotoUrl!,
                                                        fit: BoxFit.cover,
                                                        errorBuilder: (context, error,
                                                                stackTrace) =>
                                                            Image.asset(
                                                          'assets/images/app_icon.jpg',
                                                          fit: BoxFit.cover,
                                                        ),
                                                      )
                                                    : Image.asset(
                                                        'assets/images/app_icon.jpg',
                                                        fit: BoxFit.cover,
                                                      ),
                                              ),
                                            ),
                                            Positioned(
                                              right: 2,
                                              bottom: 2,
                                              child: Container(
                                                width: 30,
                                                height: 30,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: AppColors.success,
                                                  border: Border.all(
                                                    color: Colors.white,
                                                    width: 2.5,
                                                  ),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: AppColors.success
                                                          .withValues(alpha: 0.4),
                                                      blurRadius: 8,
                                                    ),
                                                  ],
                                                ),
                                                child: CustomPaint(
                                                  painter: _AnimatedCheckPainter(
                                                    progress: checkDraw,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 16),

                                      // Verified Green Badge
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: AppColors.successBg,
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: AppColors.success
                                                .withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.verified_rounded,
                                                size: 14,
                                                color: AppColors.successText),
                                            const SizedBox(width: 5),
                                            Text(
                                              l10n.loginSuccessfulBadge,
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.successText,
                                                letterSpacing: 0.8,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 12),

                                      // High-Contrast Headline
                                      Text(
                                        l10n.welcomeName(_loggedInName),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: p.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        l10n.registerReady,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          color: p.textSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 20),

                                      // Smooth Emerald-Blue Launch Bar
                                      Container(
                                        height: 5,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: p.surfaceMuted,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        alignment: Alignment.centerLeft,
                                        child: FractionallySizedBox(
                                          widthFactor: launchFill.clamp(0.06, 1.0),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(10),
                                              gradient: const LinearGradient(
                                                colors: [
                                                  AppColors.success,
                                                  AppColors.primary,
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// 3 animated chevrons rippling sequentially left-to-right on clean soft-blue pill
class _TripleWaveChevrons extends StatelessWidget {
  final double progress;
  const _TripleWaveChevrons({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final wave = (math.sin((progress * 2 * math.pi * 2) - i * 0.9) + 1) / 2;
          return Icon(
            Icons.chevron_right_rounded,
            size: 16,
            color: Color.lerp(
              AppColors.primary.withValues(alpha: 0.35),
              AppColors.primaryDark,
              wave,
            ),
          );
        }),
      ),
    );
  }
}

/// Counter-rotating 4-color Google orbital arc around the white medallion
class _MedallionOrbitPainter extends CustomPainter {
  final double rotation;
  const _MedallionOrbitPainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 1.5;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final colors = [
      const Color(0xFF4285F4),
      const Color(0xFFEA4335),
      const Color(0xFFFBBC05),
      const Color(0xFF34A853),
    ];

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 4; i++) {
      paint.color = colors[i].withValues(alpha: 0.9);
      canvas.drawArc(
        rect,
        rotation + (i * math.pi / 2),
        math.pi * 0.34,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MedallionOrbitPainter oldDelegate) =>
      oldDelegate.rotation != rotation;
}

/// Bright & Crisp White/Sky-Blue Animated 3D Room Construction & Management Scene
class _RoomMotionVideoBox extends StatelessWidget {
  final AnimationController controller;
  const _RoomMotionVideoBox({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 224,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFEFF6FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.10),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _RoomManagementVideoPainter(t: controller.value),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

/// Draws a bright, crisp 6-second continuous 3D isometric lodge/room scene on light canvas
class _RoomManagementVideoPainter extends CustomPainter {
  final double t;
  const _RoomManagementVideoPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Soft Sky-Blue Blueprint Grid
    final gridPaint = Paint()
      ..color = const Color(0xFF3B82F6).withValues(alpha: 0.08)
      ..strokeWidth = 0.8;
    const step = 24.0;
    for (double x = 0; x < w; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), gridPaint);
    }
    for (double y = 0; y < h; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }

    // 2. Ground Baseline
    final groundY = h * 0.80;
    final groundProgress = (t / 0.16).clamp(0.0, 1.0);
    canvas.drawLine(
      Offset(w * 0.14, groundY),
      Offset(w * 0.14 + (w * 0.72 * groundProgress), groundY),
      Paint()
        ..color = const Color(0xFF93C5FD)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    // 3. 3D Isometric Building Rising (0.05 -> 0.40)
    final buildProg = ((t - 0.05) / 0.34).clamp(0.0, 1.0);
    final bLeft = w * 0.25;
    final bRight = w * 0.67;
    final sideRight = w * 0.77;
    final bWidth = bRight - bLeft;
    final fullH = h * 0.44;
    final bHeight = fullH * Curves.easeOutCubic.transform(buildProg);
    final bTop = groundY - bHeight;

    if (buildProg > 0) {
      // Front face (Crisp Royal Blue)
      final frontRect = RRect.fromRectAndCorners(
        Rect.fromLTRB(bLeft, bTop, bRight, groundY),
        topLeft: const Radius.circular(6),
      );
      canvas.drawRRect(frontRect, Paint()..color = const Color(0xFF2563EB));
      canvas.drawRRect(
        frontRect,
        Paint()
          ..color = const Color(0xFF1D4ED8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );

      // 3D Isometric Right Side Wall (Deep Royal Navy)
      final sidePath = Path()
        ..moveTo(bRight, bTop)
        ..lineTo(sideRight, bTop + 12)
        ..lineTo(sideRight, groundY)
        ..lineTo(bRight, groundY)
        ..close();
      canvas.drawPath(sidePath, Paint()..color = const Color(0xFF1E3A8A));
    }

    // 3D Roof Rising (0.25 -> 0.45)
    final roofProg = ((t - 0.25) / 0.20).clamp(0.0, 1.0);
    if (roofProg > 0) {
      final roofEase = Curves.easeOutBack.transform(roofProg).clamp(0.0, 1.15);
      final apexY = bTop - (h * 0.16 * roofEase);
      final apexX = (bLeft + bRight) / 2;

      final frontRoof = Path()
        ..moveTo(bLeft - 12, bTop + 2)
        ..lineTo(apexX, apexY)
        ..lineTo(bRight + 8, bTop + 2)
        ..close();
      canvas.drawPath(frontRoof, Paint()..color = const Color(0xFF3B82F6));
      canvas.drawPath(
        frontRoof,
        Paint()
          ..color = const Color(0xFFF59E0B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeJoin = StrokeJoin.round,
      );

      final sideRoof = Path()
        ..moveTo(apexX, apexY)
        ..lineTo(sideRight + 8, bTop + 12)
        ..lineTo(bRight + 8, bTop + 2)
        ..close();
      canvas.drawPath(sideRoof, Paint()..color = const Color(0xFF1D4ED8));
    }

    // 4. 6 Room Windows Lighting Up Room-by-Room (0.36 -> 0.72)
    const cols = 3;
    const rows = 2;
    final winW = bWidth * 0.19;
    final winH = fullH * 0.24;
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final idx = r * cols + c;
        final start = 0.36 + idx * 0.055;
        final winProg = ((t - start) / 0.10).clamp(0.0, 1.0);
        if (winProg <= 0) continue;

        final wx = bLeft + bWidth * (0.12 + c * 0.28);
        final wy = (groundY - fullH) + fullH * (0.16 + r * 0.42);
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(wx, wy, winW, winH),
          const Radius.circular(4),
        );

        final isManaged = ((t - (start + 0.18)) / 0.10).clamp(0.0, 1.0) > 0.5;
        final fillColor = isManaged
            ? const Color(0xFFFBBF24).withValues(alpha: winProg)
            : Colors.white.withValues(alpha: 0.85 * winProg);

        canvas.drawRRect(rect, Paint()..color = fillColor);
      }
    }

    // 5. Floating Management Badges (Key, Check, Schedule Clock)
    final bob1 = math.sin(t * 2 * math.pi) * 5;
    final bob2 = math.cos(t * 2 * math.pi) * 5;

    final badge1Pop = ((t - 0.45) / 0.15).clamp(0.0, 1.0);
    if (badge1Pop > 0) {
      _drawFloatingBadge(
        canvas,
        center: Offset(w * 0.14, h * 0.38 + bob1),
        radius: 19 * Curves.easeOutBack.transform(badge1Pop).clamp(0.0, 1.2),
        bgColor: const Color(0xFFF59E0B),
        iconType: 'key',
      );
    }

    final badge2Pop = ((t - 0.58) / 0.15).clamp(0.0, 1.0);
    if (badge2Pop > 0) {
      _drawFloatingBadge(
        canvas,
        center: Offset(w * 0.87, h * 0.34 + bob2),
        radius: 19 * Curves.easeOutBack.transform(badge2Pop).clamp(0.0, 1.2),
        bgColor: const Color(0xFF10B981),
        iconType: 'check',
      );
    }

    final badge3Pop = ((t - 0.70) / 0.15).clamp(0.0, 1.0);
    if (badge3Pop > 0) {
      _drawFloatingBadge(
        canvas,
        center: Offset(w * 0.87, h * 0.68 - bob1),
        radius: 17 * Curves.easeOutBack.transform(badge3Pop).clamp(0.0, 1.2),
        bgColor: const Color(0xFF2563EB),
        iconType: 'clock',
      );
    }

    // 6. Golden Swoosh Under Building
    final swooshProg = ((t - 0.68) / 0.25).clamp(0.0, 1.0);
    if (swooshProg > 0) {
      final swooshPath = Path()
        ..moveTo(w * 0.15, groundY + 11)
        ..quadraticBezierTo(w * 0.50, groundY + 26, w * 0.85, groundY + 8);
      final swooshPaint = Paint()
        ..color = const Color(0xFFF59E0B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;
      for (final m in swooshPath.computeMetrics()) {
        canvas.drawPath(m.extractPath(0, m.length * swooshProg), swooshPaint);
      }
    }
  }

  void _drawFloatingBadge(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color bgColor,
    required String iconType,
  }) {
    if (radius <= 0) return;

    canvas.drawCircle(
      center,
      radius + 5,
      Paint()..color = bgColor.withValues(alpha: 0.18),
    );
    canvas.drawCircle(center, radius, Paint()..color = bgColor);

    final iconPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (iconType == 'check') {
      final p = Path()
        ..moveTo(center.dx - radius * 0.36, center.dy)
        ..lineTo(center.dx - radius * 0.08, center.dy + radius * 0.28)
        ..lineTo(center.dx + radius * 0.40, center.dy - radius * 0.28);
      canvas.drawPath(p, iconPaint);
    } else if (iconType == 'key') {
      canvas.drawCircle(
        Offset(center.dx - radius * 0.18, center.dy),
        radius * 0.22,
        iconPaint,
      );
      canvas.drawLine(
        Offset(center.dx + radius * 0.04, center.dy),
        Offset(center.dx + radius * 0.42, center.dy),
        iconPaint,
      );
      canvas.drawLine(
        Offset(center.dx + radius * 0.30, center.dy),
        Offset(center.dx + radius * 0.30, center.dy + radius * 0.18),
        iconPaint,
      );
    } else {
      canvas.drawCircle(center, radius * 0.42, iconPaint);
      canvas.drawLine(
        center,
        Offset(center.dx, center.dy - radius * 0.24),
        iconPaint,
      );
      canvas.drawLine(
        center,
        Offset(center.dx + radius * 0.22, center.dy + radius * 0.08),
        iconPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RoomManagementVideoPainter oldDelegate) =>
      oldDelegate.t != t;
}

/// Crisp vector 4-color Google 'G' logo painter
class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double strokeWidth = w * 0.21;
    final Rect rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      w - strokeWidth,
      h - strokeWidth,
    );

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -math.pi * 0.8, math.pi * 0.58, false, paint);

    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, math.pi * 0.78, math.pi * 0.44, false, paint);

    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, math.pi * 0.16, math.pi * 0.64, false, paint);

    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.05, math.pi * 0.26, false, paint);

    final Paint barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.5, h * 0.41, w * 0.48, strokeWidth * 0.92),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Draws a smooth stroke-by-stroke checkmark inside the avatar badge
class _AnimatedCheckPainter extends CustomPainter {
  final double progress;
  const _AnimatedCheckPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.26, h * 0.52)
      ..lineTo(w * 0.44, h * 0.69)
      ..lineTo(w * 0.75, h * 0.34);

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedCheckPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Multi-wave confetti ribbons & circles behind the popup
class _CelebrationSparklesPainter extends CustomPainter {
  final double progress;
  const _CelebrationSparklesPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final colors = [
      const Color(0xFF10B981),
      const Color(0xFF2563EB),
      const Color(0xFFF59E0B),
      const Color(0xFFEC4899),
      const Color(0xFF8B5CF6),
    ];

    final opacity = (1.0 - progress).clamp(0.0, 1.0);
    const particleCount = 32;
    final maxDist = math.min(size.width, size.height) * 0.56;

    for (int i = 0; i < particleCount; i++) {
      final angle = (i * 2 * math.pi) / particleCount + (i % 3) * 0.14;
      final speedScale = 0.65 + (i % 4) * 0.16;
      final dist = 48 + (maxDist * speedScale) * progress;
      final gravityDrop = 42 * progress * progress;

      final dx = center.dx + math.cos(angle) * dist;
      final dy = center.dy + math.sin(angle) * dist + gravityDrop;

      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      if (i % 2 == 0) {
        canvas.save();
        canvas.translate(dx, dy);
        canvas.rotate(progress * 6.0 + i);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-4.5, -2.5, 9, 5),
            const Radius.circular(1.5),
          ),
          paint,
        );
        canvas.restore();
      } else {
        final dotSize = (3.5 + (i % 3) * 1.2) * (1.0 - progress * 0.35);
        canvas.drawCircle(Offset(dx, dy), dotSize, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationSparklesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
