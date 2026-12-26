import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/core/localization/widgets/language_switcher_button.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/core/theme/widgets/theme_toggle_button.dart';
import 'package:rentmt/features/auth/presentation/screens/login_screen.dart';
import '../../data/models/business_type.dart';
import '../../data/repositories/business_repository.dart';
import '../bloc/business_bloc.dart';

class BusinessSelectionScreen extends StatefulWidget {
  final BusinessType? previousType;
  final bool isOnboarding;

  const BusinessSelectionScreen({
    super.key,
    this.previousType,
    this.isOnboarding = false,
  });

  @override
  State<BusinessSelectionScreen> createState() =>
      _BusinessSelectionScreenState();
}

class _BusinessSelectionScreenState extends State<BusinessSelectionScreen> {
  late BusinessType _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.previousType ?? BusinessType.roomPg;
  }

  String _titleFor(BuildContext context, BusinessType type) {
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

  String _descFor(BuildContext context, BusinessType type) {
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final isDark = context.isDark;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with optional Back + Theme + Language
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  if (widget.previousType != null || widget.isOnboarding)
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        if (widget.isOnboarding) {
                          Navigator.pop(context);
                        } else {
                          context.read<BusinessBloc>().add(
                                CancelBusinessSwitchEvent(widget.previousType!),
                              );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.border),
                        ),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: p.textPrimary,
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.appBarGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'ManageX',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  const Spacer(),
                  const ThemeToggleButton(),
                  const SizedBox(width: 8),
                  const LanguageSwitcherButton(),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.selectBusinessTitle,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: p.textPrimary,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.selectBusinessSubtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: p.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    for (final type in BusinessType.values) ...[
                      _buildBusinessCard(context, type, isDark),
                      const SizedBox(height: 14),
                    ],
                  ],
                ),
              ),
            ),

            // Sticky Continue Button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedType.accentColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () async {
                    if (widget.isOnboarding) {
                      await BusinessRepository()
                          .savePendingOnboardingBusiness(_selectedType);
                      if (!context.mounted) return;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    } else {
                      context
                          .read<BusinessBloc>()
                          .add(SelectBusinessTypeEvent(_selectedType));
                    }
                  },
                  icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                  label: Text(
                    l10n.continueButton,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessCard(
    BuildContext context,
    BusinessType type,
    bool isDark,
  ) {
    final p = context.palette;
    final isSelected = _selectedType == type;
    final accent = type.accentColor;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => setState(() => _selectedType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? accent.withValues(alpha: isDark ? 0.22 : 0.08)
              : p.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? accent : p.border,
            width: isSelected ? 2.0 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? accent.withValues(alpha: isDark ? 0.28 : 0.16)
                  : p.bottomDepthShadow.withValues(alpha: isDark ? 0.35 : 0.25),
              blurRadius: isSelected ? 14 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: isDark ? 0.26 : 0.14),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                type.icon,
                color: isDark ? Colors.white : accent,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _titleFor(context, type),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _descFor(context, type),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: p.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? accent : Colors.transparent,
                border: Border.all(
                  color: isSelected ? accent : p.border,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
