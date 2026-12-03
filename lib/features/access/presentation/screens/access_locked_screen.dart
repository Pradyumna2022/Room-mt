import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/features/access/data/models/device_access_model.dart';
import 'package:rentmt/features/access/presentation/bloc/access_bloc.dart';
import 'package:rentmt/features/access/presentation/bloc/access_event.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_event.dart';
import 'package:rentmt/features/auth/presentation/screens/login_screen.dart';

class AccessLockedScreen extends StatelessWidget {
  final DeviceAccessModel access;

  const AccessLockedScreen({super.key, required this.access});

  @override
  Widget build(BuildContext context) {
    final String title;
    final String subtitle;
    final IconData icon;
    final Color accentColor;
    final Color accentBg;

    switch (access.status) {
      case DeviceAccessStatus.clockTampered:
        title = 'Phone ki Date / Time Galat Hai';
        subtitle =
            'Aapke phone ki date ya time peeche set ki gayi hai. Sahi date/time set karke Refresh dabayein.';
        icon = Icons.schedule_rounded;
        accentColor = AppColors.warningText;
        accentBg = AppColors.warningBg;
        break;
      case DeviceAccessStatus.blocked:
        title = 'App Access Band Hai';
        subtitle =
            'Admin dwara is phone ka access abhi band kar diya gaya hai. Chalu karwane ke liye sampark karein.';
        icon = Icons.block_rounded;
        accentColor = AppColors.dangerText;
        accentBg = AppColors.dangerBg;
        break;
      case DeviceAccessStatus.trialExpired:
      default:
        title = '7-Din ka Free Demo Khatam';
        subtitle =
            'Is phone par aapka 7-din ka free trial poora ho chuka hai. Aage use karne ke liye Admin se approve karwayein.';
        icon = Icons.lock_clock_rounded;
        accentColor = AppColors.dangerText;
        accentBg = AppColors.dangerBg;
        break;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 440),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      color: accentBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 38, color: accentColor),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Device ID Card so client can share screenshot / code for approval
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Aapka Device Code (Admin ko bhejein)',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: SelectableText(
                                access.deviceId,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'Copy Code',
                              icon: const Icon(Icons.copy_rounded,
                                  size: 18, color: AppColors.primary),
                              constraints:
                                  const BoxConstraints(minWidth: 32, minHeight: 32),
                              padding: EdgeInsets.zero,
                              onPressed: () {
                                Clipboard.setData(
                                    ClipboardData(text: access.deviceId));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('Device Code copy ho gaya!'),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10)),
                                    backgroundColor: AppColors.primary,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        if (access.deviceModel.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            access.deviceModel,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Refresh Status Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      label: const Text(
                        'Status Check Karein',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      onPressed: () {
                        context.read<AccessBloc>().add(CheckDeviceAccess());
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Logout Button
                  TextButton.icon(
                    icon: const Icon(Icons.logout_rounded,
                        size: 17, color: AppColors.textSecondary),
                    label: const Text(
                      'Logout Karein',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () {
                      context.read<AuthBloc>().add(SignOutRequested());
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
