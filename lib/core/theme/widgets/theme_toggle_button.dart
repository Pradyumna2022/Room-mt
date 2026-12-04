import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/core/theme/bloc/theme_bloc.dart';

/// Compact 1-tap Sun/Moon toggle pill that switches the entire app between
/// Light Mode and Dark Mode cleanly without altering host screen layout.
class ThemeToggleButton extends StatelessWidget {
  final bool darkOverlay;

  const ThemeToggleButton({
    super.key,
    this.darkOverlay = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) {
        final isDark = state.isDark;
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            HapticFeedback.selectionClick();
            context.read<ThemeBloc>().add(ToggleThemeEvent());
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
            decoration: BoxDecoration(
              color: darkOverlay
                  ? p.surface.withValues(alpha: 0.92)
                  : p.inputFill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark
                    ? const Color(0xFFFBBF24).withValues(alpha: 0.35)
                    : AppColors.primary.withValues(alpha: 0.22),
              ),
              boxShadow: darkOverlay
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                key: ValueKey(isDark),
                size: 16,
                color: isDark ? const Color(0xFFFBBF24) : AppColors.primary,
              ),
            ),
          ),
        );
      },
    );
  }
}
