import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/core/localization/widgets/language_switcher_button.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/core/theme/widgets/theme_toggle_button.dart';
import 'package:rentmt/features/access/data/models/device_access_model.dart';
import 'package:rentmt/features/access/presentation/bloc/access_bloc.dart';
import 'package:rentmt/features/access/presentation/bloc/access_event.dart';
import 'package:rentmt/features/access/presentation/bloc/access_state.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_event.dart';
import 'package:rentmt/features/auth/presentation/screens/login_screen.dart';

class AccessLockedScreen extends StatefulWidget {
  final DeviceAccessModel access;

  const AccessLockedScreen({super.key, required this.access});

  @override
  State<AccessLockedScreen> createState() => _AccessLockedScreenState();
}

class _AccessLockedScreenState extends State<AccessLockedScreen> {
  static const String _supportWhatsAppNumber = '917275284364';

  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _openWhatsApp(DeviceAccessModel access) async {
    final user = FirebaseAuth.instance.currentUser;
    final name = (user?.displayName ?? '').trim();
    final email = (user?.email ?? access.lastEmail).trim();
    final phoneModel = access.deviceModel.trim();

    final lines = <String>[
      'Namaste, mera ManageX 7-day trial khatam ho gaya hai (app work nahi kar raha hai). Please activate kar dein.',
      if (name.isNotEmpty) 'Name: $name',
      if (email.isNotEmpty) 'Email: $email',
      'Device ID: ${access.deviceId}',
      if (phoneModel.isNotEmpty) 'Phone Model: $phoneModel',
    ];
    final message = Uri.encodeComponent(lines.join('\n'));
    final uri = Uri.parse('https://wa.me/$_supportWhatsAppNumber?text=$message');

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.readL10n.whatsappOpenFailed),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.readL10n.whatsappOpenFailed),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  void _submitRequest() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<AccessBloc>().add(
          SubmitActivationRequest(phone: _phoneController.text.trim()),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;

    return BlocConsumer<AccessBloc, AccessState>(
      listener: (context, state) {
        if (state is AccessResolved && state.requestError != null) {
          final err = state.requestError!;
          final baseMsg = context.readL10n.activationRequestFailed;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$baseMsg\n($err)'),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 6),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      },
      builder: (context, state) {
        final currentAccess =
            state is AccessResolved ? state.access : widget.access;
        final isSubmitting =
            state is AccessResolved && state.isSubmittingRequest;

        final String title;
        final String subtitle;
        final IconData icon;
        final Color accentColor;
        final Color accentBg;

        switch (currentAccess.status) {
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
                  const SizedBox(height: 18),

                  if (currentAccess.status == DeviceAccessStatus.trialExpired ||
                      currentAccess.status == DeviceAccessStatus.blocked) ...[
                    // 1-Tap Direct WhatsApp Button (Easiest for users)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF25D366),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _openWhatsApp(currentAccess),
                        icon: const Icon(Icons.chat_rounded, size: 22),
                        label: Text(
                          l10n.whatsappActivateButton,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.whatsappActivateHint,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: p.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (currentAccess.status == DeviceAccessStatus.trialExpired) ...[
                    Row(
                      children: [
                        Expanded(child: Divider(color: p.border)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            l10n.orSendNumberLabel,
                            style: TextStyle(
                              fontSize: 11,
                              color: p.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: p.border)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (!currentAccess.activationRequested)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.surfaceElevated,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.success.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.requestActivationTitle,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                maxLength: 10,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                                decoration: InputDecoration(
                                  counterText: '',
                                  hintText: l10n.requestPhoneHint,
                                  hintStyle: TextStyle(color: p.textMuted),
                                  prefixIcon: const Icon(
                                    Icons.phone_android_rounded,
                                    color: AppColors.success,
                                  ),
                                  filled: true,
                                  fillColor: p.inputFill,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: p.border),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: p.border),
                                  ),
                                ),
                                validator: (val) {
                                  final v = (val ?? '').trim();
                                  if (v.length != 10) {
                                    return l10n.errMobileTenDigits;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.success,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed:
                                      isSubmitting ? null : _submitRequest,
                                  icon: isSubmitting
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.send_rounded,
                                          size: 18,
                                        ),
                                  label: Text(
                                    l10n.submitActivationRequestButton,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.successSoftBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.success.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              color: p.successOnSoft,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.activationRequestSentTitle,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                      color: p.successOnSoft,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    l10n.activationRequestSentDesc(
                                      currentAccess.requestPhone,
                                    ),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: p.textPrimary,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 14),
                  ],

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
                                currentAccess.deviceId,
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
                                    ClipboardData(text: currentAccess.deviceId));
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
                        if (currentAccess.deviceModel.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            currentAccess.deviceModel,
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
      },
    );
  }
}
