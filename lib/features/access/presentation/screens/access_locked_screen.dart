import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/core/localization/widgets/language_switcher_button.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/core/theme/widgets/theme_toggle_button.dart';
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
    final l10n = context.l10n;
    final p = context.palette;
    final String title;
    final String subtitle;
    final IconData icon;
    final Color accentColor;
    final Color accentBg;

    switch (access.status) {
      case DeviceAccessStatus.clockTampered:
        title = l10n.clockTamperedTitle;
        subtitle = l10n.clockTamperedSubtitle;
        icon = Icons.schedule_rounded;
        accentColor = p.warningOnSoft;
        accentBg = p.warningSoftBg;
        break;
      case DeviceAccessStatus.blocked:
        title = l10n.appBlockedTitle;
        subtitle = l10n.appBlockedSubtitle;
        icon = Icons.block_rounded;
        accentColor = p.dangerOnSoft;
        accentBg = p.dangerSoftBg;
        break;
      case DeviceAccessStatus.trialExpired:
      default:
        title = l10n.trialExpiredTitle;
        subtitle = l10n.trialExpiredSubtitle;
        icon = Icons.lock_clock_rounded;
        accentColor = p.dangerOnSoft;
        accentBg = p.dangerSoftBg;
        break;
    }

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 440),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: p.border, width: 1.2),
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
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: p.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Device ID Card so client can share screenshot / code for approval
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: p.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.border),
                    ),
                    child: Column(
                      children: [
                        Text(
                          l10n.deviceCodeInstruction,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: p.textSecondary,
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
                              tooltip: l10n.copyCode,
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
                                    content: Text(context.readL10n.deviceCodeCopied),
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
                      label: Text(
                        l10n.checkStatusButton,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      onPressed: () {
                        context.read<AccessBloc>().add(CheckDeviceAccess());
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Logout Button
                  TextButton.icon(
                    icon: Icon(Icons.logout_rounded,
                        size: 17, color: p.textSecondary),
                    label: Text(
                      l10n.logoutAction,
                      style: TextStyle(
                        color: p.textSecondary,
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
        const Positioned(
          top: 8,
          right: 16,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ThemeToggleButton(darkOverlay: true),
              SizedBox(width: 8),
              LanguageSwitcherButton(darkOverlay: true),
            ],
          ),
        ),
      ],
    ),
  ),
);
  }
}
