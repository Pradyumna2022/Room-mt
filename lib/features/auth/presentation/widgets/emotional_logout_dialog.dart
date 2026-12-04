import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:rentmt/core/constants/app_colors.dart';

class EmotionalLogoutDialog extends StatefulWidget {
  final VoidCallback onConfirmLogout;

  const EmotionalLogoutDialog({
    super.key,
    required this.onConfirmLogout,
  });

  @override
  State<EmotionalLogoutDialog> createState() => _EmotionalLogoutDialogState();
}

class _EmotionalLogoutDialogState extends State<EmotionalLogoutDialog>
    with TickerProviderStateMixin {
  late final AnimationController _cryController;
  late final AnimationController _entryController;
  late final Animation<double> _scaleAnim;

  bool _isHappyToStay = false;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _scaleAnim = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOutBack,
    );
    _entryController.forward();

    _cryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _cryController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  Future<void> _handleStay() async {
    if (_isHappyToStay) return;
    setState(() => _isHappyToStay = true);
    await Future.delayed(const Duration(milliseconds: 380));
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Center(
        child: ScaleTransition(
          scale: _scaleAnim,
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              constraints: const BoxConstraints(maxWidth: 360),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: _isHappyToStay
                      ? AppColors.success.withValues(alpha: 0.45)
                      : AppColors.danger.withValues(alpha: 0.22),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.16),
                    blurRadius: 32,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(27),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Soft Pastel Top Stage with Crying Mascot
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.only(top: 22, bottom: 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _isHappyToStay
                              ? [AppColors.successBg, Colors.white]
                              : [const Color(0xFFFFF1F2), Colors.white],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: AnimatedBuilder(
                        animation: _cryController,
                        builder: (context, _) {
                          final t = _cryController.value;
                          final shiverX = _isHappyToStay
                              ? 0.0
                              : math.sin(t * 2 * math.pi * 6) * 1.4;
                          final bobY = _isHappyToStay
                              ? -math.sin(t * 2 * math.pi * 2).abs() * 6
                              : math.sin(t * 2 * math.pi * 2) * 2.5;

                          return Transform.translate(
                            offset: Offset(shiverX, bobY),
                            child: SizedBox(
                              width: 120,
                              height: 112,
                              child: CustomPaint(
                                painter: _CryingMascotPainter(
                                  t: t,
                                  isHappy: _isHappyToStay,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Content & Buttons
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 2, 22, 22),
                      child: Column(
                        children: [
                          Text(
                            _isHappyToStay
                                ? 'Yay! Shukriya Rukne Ke Liye 🥰'
                                : 'Arey! Chhod Kar Mat Jao 🥺',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 19.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isHappyToStay
                                ? 'Chaliye wapas kaam shuru karte hain!'
                                : 'Aapke bina RoomP akela pad jayega... Kya aap sach me logout karna chahte hain?',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Reassurance Pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 11, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.lock_outline_rounded,
                                    size: 13.5, color: AppColors.primaryDark),
                                SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Aapke sabhi kirayedar & hisab safe rahenge',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Primary Stay Button (Prominent Royal Blue Gradient)
                          Container(
                            width: double.infinity,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: _isHappyToStay
                                  ? const LinearGradient(
                                      colors: [AppColors.success, Color(0xFF059669)],
                                    )
                                  : AppColors.appBarGradient,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: (_isHappyToStay
                                          ? AppColors.success
                                          : AppColors.primary)
                                      .withValues(alpha: 0.30),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: _handleStay,
                              child: Text(
                                _isHappyToStay
                                    ? 'Wapas Jaa Rahe Hain... ✨'
                                    : 'Nahi, Yahi Ruko 💙',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Subtle Secondary Logout Button
                          SizedBox(
                            width: double.infinity,
                            height: 42,
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.dangerText,
                                backgroundColor:
                                    AppColors.dangerBg.withValues(alpha: 0.65),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.logout_rounded, size: 17),
                              label: const Text(
                                'Haan, Logout Karein',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                widget.onConfirmLogout();
                              },
                            ),
                          ),
                        ],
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

/// Cute animated RoomP crying mascot with streaming teardrops & sad quivering face
class _CryingMascotPainter extends CustomPainter {
  final double t;
  final bool isHappy;

  const _CryingMascotPainter({required this.t, required this.isHappy});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h * 0.56;

    // 1. Soft Shadow Under Character
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.94), width: 64, height: 10),
      Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.08),
    );

    // 2. Cute House-Shaped Head/Body (RoomP Mascot!)
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy + 4), width: 72, height: 64),
      const Radius.circular(22),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..shader = LinearGradient(
          colors: isHappy
              ? const [Color(0xFF34D399), Color(0xFF059669)]
              : const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(bodyRect.outerRect),
    );

    // Cute Golden Roof Crown on Mascot Head
    final roofPath = Path()
      ..moveTo(cx - 32, cy - 22)
      ..lineTo(cx, cy - 44)
      ..lineTo(cx + 32, cy - 22)
      ..close();
    canvas.drawPath(
      roofPath,
      Paint()
        ..color = const Color(0xFFFBBF24)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      roofPath,
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeJoin = StrokeJoin.round,
    );

    if (isHappy) {
      // Happy Squinting Eyes (^ ^) & Big Smile!
      final happyPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;

      for (final dx in [-15.0, 15.0]) {
        final eyeArc = Path()
          ..moveTo(cx + dx - 6, cy + 2)
          ..quadraticBezierTo(cx + dx, cy - 6, cx + dx + 6, cy + 2);
        canvas.drawPath(eyeArc, happyPaint);
      }

      // Rosy cheeks
      canvas.drawCircle(
        Offset(cx - 21, cy + 10),
        4.5,
        Paint()..color = const Color(0xFFFCA5A5).withValues(alpha: 0.7),
      );
      canvas.drawCircle(
        Offset(cx + 21, cy + 10),
        4.5,
        Paint()..color = const Color(0xFFFCA5A5).withValues(alpha: 0.7),
      );

      // Big happy smile
      final smile = Path()
        ..moveTo(cx - 11, cy + 14)
        ..quadraticBezierTo(cx, cy + 25, cx + 11, cy + 14);
      canvas.drawPath(smile, happyPaint);
      return;
    }

    // 3. Crying Puppy Eyes + Watery Pools
    for (final side in [-1.0, 1.0]) {
      final ex = cx + side * 15;
      final ey = cy + 1;

      // Sad tilted eyebrow
      canvas.drawLine(
        Offset(ex - side * 7, ey - 10),
        Offset(ex + side * 6, ey - 14),
        Paint()
          ..color = const Color(0xFFDBEAFE)
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round,
      );

      // Big eye white
      canvas.drawCircle(Offset(ex, ey), 8.2, Paint()..color = Colors.white);
      // Pupil wobbling slightly
      final wobble = math.sin(t * 2 * math.pi * 2) * 0.8;
      canvas.drawCircle(
        Offset(ex + wobble, ey + 1),
        4.6,
        Paint()..color = const Color(0xFF0F172A),
      );
      // Glistening watery highlight dots
      canvas.drawCircle(
        Offset(ex - 2.0, ey - 2.2),
        2.1,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(ex + 2.2, ey + 2.5),
        1.2,
        Paint()..color = const Color(0xFFBAE6FD),
      );

      // 4. Streaming Animated Teardrops (2 staggered drops per eye!)
      for (int d = 0; d < 2; d++) {
        final dropProg = (t + d * 0.5 + (side > 0 ? 0.2 : 0.0)) % 1.0;
        final dropY = ey + 7 + dropProg * 30;
        final dropAlpha = (1.0 - dropProg).clamp(0.0, 1.0);
        final tearColor = const Color(0xFF7DD3FC).withValues(alpha: dropAlpha);

        final tearPath = Path()
          ..moveTo(ex, dropY - 5)
          ..quadraticBezierTo(ex + 4.5, dropY + 2, ex, dropY + 5)
          ..quadraticBezierTo(ex - 4.5, dropY + 2, ex, dropY - 5)
          ..close();
        canvas.drawPath(tearPath, Paint()..color = tearColor);
      }
    }

    // 5. Quivering Sad Mouth
    final quiver = math.sin(t * 2 * math.pi * 5) * 1.2;
    final sadMouth = Path()
      ..moveTo(cx - 10, cy + 20)
      ..quadraticBezierTo(cx, cy + 12 + quiver, cx + 10, cy + 20);
    canvas.drawPath(
      sadMouth,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round,
    );

    // 6. Floating Tiny Broken Heart Bubble on Top-Right
    final heartFloat = math.sin(t * 2 * math.pi) * 4;
    final hx = cx + 44;
    final hy = cy - 28 + heartFloat;
    final heartPaint = Paint()
      ..color = const Color(0xFFFB7185).withValues(alpha: 0.9);
    canvas.drawCircle(Offset(hx - 3.5, hy), 4.0, heartPaint);
    canvas.drawCircle(Offset(hx + 3.5, hy), 4.0, heartPaint);
    final hBottom = Path()
      ..moveTo(hx - 7.3, hy + 1.2)
      ..lineTo(hx, hy + 9.5)
      ..lineTo(hx + 7.3, hy + 1.2)
      ..close();
    canvas.drawPath(hBottom, heartPaint);
  }

  @override
  bool shouldRepaint(covariant _CryingMascotPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.isHappy != isHappy;
}
