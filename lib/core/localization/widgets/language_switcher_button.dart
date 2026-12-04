import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/localization/app_language.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';

/// Compact pill menu button for instant switching between Hindi, English & Tamil
/// without disturbing the host screen's layout.
class LanguageSwitcherButton extends StatelessWidget {
  final bool darkOverlay;

  const LanguageSwitcherButton({
    super.key,
    this.darkOverlay = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BlocBuilder<LanguageBloc, LanguageState>(
      builder: (context, state) {
        final current = state.language;

        return PopupMenuButton<AppLanguage>(
          initialValue: current,
          tooltip: state.strings.languageLabel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: p.surface,
          elevation: 8,
          onSelected: (selected) {
            HapticFeedback.selectionClick();
            context.read<LanguageBloc>().add(ChangeLanguageEvent(selected));
          },
          itemBuilder: (context) {
            return AppLanguage.values.map((lang) {
              final isSelected = lang == current;
              return PopupMenuItem<AppLanguage>(
                value: lang,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : p.primarySoftBg.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        lang.shortCode,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isSelected ? Colors.white : p.primaryOnSoft,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        lang.nativeName,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected
                              ? p.primaryOnSoft
                              : p.textPrimary,
                        ),
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: 8),
                      Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: p.primaryOnSoft,
                      ),
                    ],
                  ],
                ),
              );
            }).toList();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
            decoration: BoxDecoration(
              color: darkOverlay
                  ? p.surface.withValues(alpha: 0.92)
                  : p.inputFill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.25),
              ),
              boxShadow: darkOverlay
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: context.isDark ? 0.28 : 0.08,
                        ),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.translate_rounded,
                  size: 15,
                  color: p.primaryOnSoft,
                ),
                const SizedBox(width: 4),
                Text(
                  current.shortCode,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: p.primaryOnSoft,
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
