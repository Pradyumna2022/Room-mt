import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_event.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_state.dart';
import 'package:rentmt/features/dashboard/presentation/screens/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideUp;

  late final AnimationController _successController;
  late final Animation<double> _successScale;
  late final Animation<double> _sparkleProgress;

  bool _loginSuccess = false;
  String _loggedInName = '';

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _fadeIn = CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic));
    _entryController.forward();

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    );
    _successScale = CurvedAnimation(
      parent: _successController,
      curve: const Interval(0.0, 0.55, curve: Curves.elasticOut),
    );
    _sparkleProgress = CurvedAnimation(
      parent: _successController,
      curve: const Interval(0.1, 1.0, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _entryController.dispose();
    _successController.dispose();
    super.dispose();
  }

  Future<void> _handleAuthSuccess(Authenticated state) async {
    if (_loginSuccess) return;
    final name = (state.user.displayName != null && state.user.displayName!.isNotEmpty)
        ? state.user.displayName!.split(' ').first
        : 'Dost';

    setState(() {
      _loginSuccess = true;
      _loggedInName = name;
    });

    await _successController.forward();
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MainNavigationScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Authenticated) {
            _handleAuthSuccess(state);
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Login nahi ho paya: ${state.message}'),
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
              // Subtle top-right and bottom-left ambient decorative circles
              Positioned(
                top: -70,
                right: -60,
                child: Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.06),
                  ),
                ),
              ),
              Positioned(
                bottom: -80,
                left: -60,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.success.withValues(alpha: 0.06),
                  ),
                ),
              ),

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
                                    horizontal: 24.0, vertical: 20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    const Spacer(),

                          // App Logo Badge with Uploaded RoomP Icon
                          Center(
                            child: Container(
                              width: 92,
                              height: 92,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.28),
                                    blurRadius: 22,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Image.asset(
                                  'assets/images/app_icon.jpg',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Simple, clear Hindi/Hinglish Headline
                          const Text(
                            'RoomP',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Apne sabhi rooms aur kirayedar ka\npoore mahine ka aasan hisab',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Clean Simple Highlights (no jargon!)
                          _buildSimpleCard(
                            icon: Icons.people_alt_rounded,
                            iconBg: AppColors.primaryLight,
                            iconColor: AppColors.primary,
                            title: 'Sabhi Kirayedar Ek Jagah',
                            subtitle: 'Kaun kis room me hai, turant dekhein',
                          ),
                          const SizedBox(height: 12),
                          _buildSimpleCard(
                            icon: Icons.account_balance_wallet_rounded,
                            iconBg: AppColors.successBg,
                            iconColor: AppColors.successText,
                            title: 'Jama aur Baki ka Hisab',
                            subtitle: 'Kitna mila aur kitna baki hai, sab clear',
                          ),
                          const SizedBox(height: 12),
                          _buildSimpleCard(
                            icon: Icons.notifications_active_rounded,
                            iconBg: AppColors.warningBg,
                            iconColor: AppColors.warningText,
                            title: '2 Din Pehle Yaad Dilaye',
                            subtitle: 'Mahina khatam hone se pehle alert milega',
                          ),

                          const Spacer(),

                          // Morphing Animated Google Login Button
                          Center(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 360),
                              curve: Curves.easeInOutBack,
                              width: isCompact
                                  ? 60.0
                                  : (viewportConstraints.maxWidth - 48).clamp(200.0, 520.0),
                              height: isCompact ? 60.0 : 56.0,
                              decoration: BoxDecoration(
                                color: _loginSuccess ? AppColors.success : AppColors.surface,
                                borderRadius: BorderRadius.circular(isCompact ? 30 : 16),
                                border: Border.all(
                                  color: _loginSuccess
                                      ? AppColors.success
                                      : AppColors.border,
                                  width: 1.4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: (_loginSuccess
                                            ? AppColors.success
                                            : const Color(0xFF0F172A))
                                        .withValues(alpha: _loginSuccess ? 0.35 : 0.08),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(isCompact ? 30 : 16),
                                  onTap: isCompact
                                      ? null
                                      : () {
                                          context
                                              .read<AuthBloc>()
                                              .add(GoogleSignInRequested());
                                        },
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 220),
                                    child: _loginSuccess
                                        ? const Icon(
                                            Icons.check_rounded,
                                            key: ValueKey('done'),
                                            color: Colors.white,
                                            size: 30,
                                          )
                                        : isLoading
                                            ? const SizedBox(
                                                key: ValueKey('loading'),
                                                width: 26,
                                                height: 26,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2.8,
                                                  color: AppColors.primary,
                                                ),
                                              )
                                            : Padding(
                                                key: const ValueKey('btn'),
                                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      const SizedBox(
                                                        width: 24,
                                                        height: 24,
                                                        child: CustomPaint(
                                                          painter: _GoogleLogoPainter(),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 12),
                                                      const Text(
                                                        'Google se Login Karein',
                                                        style: TextStyle(
                                                          fontSize: 15.5,
                                                          fontWeight: FontWeight.bold,
                                                          color: AppColors.textPrimary,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Container(
                                                        padding: const EdgeInsets.all(4),
                                                        decoration: BoxDecoration(
                                                          color: AppColors.primaryLight,
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        child: const Icon(
                                                          Icons.arrow_forward_rounded,
                                                          size: 16,
                                                          color: AppColors.primary,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.verified_user_rounded,
                                  size: 14, color: AppColors.success),
                              SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '100% Safe • Data aapke Google account me surakshit rahega',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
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

              // WOW Login Success Celebration Overlay
              if (_loginSuccess)
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _successController,
                    builder: (context, _) {
                      return Container(
                        color: const Color(0xFF0F172A)
                            .withValues(alpha: 0.72 * _successController.value.clamp(0.0, 1.0)),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Bursting Celebration Sparkles
                            CustomPaint(
                              size: const Size(260, 260),
                              painter: _CelebrationSparklesPainter(
                                progress: _sparkleProgress.value,
                              ),
                            ),
                            ScaleTransition(
                              scale: _successScale,
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 32),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 28, vertical: 28),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.success.withValues(alpha: 0.35),
                                      blurRadius: 28,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 68,
                                      height: 68,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [Color(0xFF10B981), Color(0xFF059669)],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 38,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Swagat hai, $_loggedInName! 🎉',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Login safal raha! Aapka Kirayedar Register khul raha hai...',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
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

  Widget _buildSimpleCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Crisp vector 4-color Google 'G' logo painter (no image asset required)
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

    // Red top arc
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -math.pi * 0.8, math.pi * 0.58, false, paint);

    // Yellow left arc
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, math.pi * 0.78, math.pi * 0.44, false, paint);

    // Green bottom arc
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, math.pi * 0.16, math.pi * 0.64, false, paint);

    // Blue right arc
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.05, math.pi * 0.26, false, paint);

    // Blue horizontal bar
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

/// Subtle burst of confetti/sparkles around the login success card
class _CelebrationSparklesPainter extends CustomPainter {
  final double progress;
  const _CelebrationSparklesPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final colors = [
      const Color(0xFF10B981),
      const Color(0xFF3B82F6),
      const Color(0xFFF59E0B),
      const Color(0xFFEC4899),
      const Color(0xFF8B5CF6),
    ];

    const particleCount = 16;
    final maxRadius = size.width * 0.48;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    for (int i = 0; i < particleCount; i++) {
      final angle = (i * 2 * math.pi) / particleCount;
      final radius = 40 + (maxRadius - 40) * progress;
      final dx = center.dx + math.cos(angle) * radius;
      final dy = center.dy + math.sin(angle) * radius;

      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      final dotSize = (i.isEven ? 6.0 : 4.0) * (1.0 - progress * 0.4);
      canvas.drawCircle(Offset(dx, dy), dotSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationSparklesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
