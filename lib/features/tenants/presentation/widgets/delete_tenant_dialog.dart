import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/core/utils/billing_cycle_helper.dart';
import 'package:rentmt/features/tenants/data/models/tenant_model.dart';

/// Cushioned pearl-white animated confirmation dialog before permanently
/// removing a tenant record.
class DeleteTenantDialog extends StatefulWidget {
  final TenantModel tenant;
  final double effectiveDue;
  final VoidCallback onConfirmDelete;
  final bool isCheckout;

  const DeleteTenantDialog({
    super.key,
    required this.tenant,
    required this.effectiveDue,
    required this.onConfirmDelete,
    this.isCheckout = false,
  });

  /// Shows the animated modal dialog with a blurred backdrop.
  static Future<void> show({
    required BuildContext context,
    required TenantModel tenant,
    required double effectiveDue,
    required VoidCallback onConfirmDelete,
    bool isCheckout = false,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Delete Kirayedar',
      barrierColor: const Color(0xFF0F172A).withValues(alpha: 0.42),
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (ctx, anim1, anim2) => DeleteTenantDialog(
        tenant: tenant,
        effectiveDue: effectiveDue,
        isCheckout: isCheckout,
        onConfirmDelete: () {
          Navigator.pop(ctx);
          onConfirmDelete();
        },
      ),
      transitionBuilder: (ctx, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: child,
        );
      },
    );
  }

  @override
  State<DeleteTenantDialog> createState() => _DeleteTenantDialogState();
}

class _DeleteTenantDialogState extends State<DeleteTenantDialog>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _scaleAnim = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOutBack,
    );
    _entryController.forward();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _entryController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final tenant = widget.tenant;
    final due = widget.effectiveDue;
    final hasDue = due > 0;
    final initial = tenant.name.isNotEmpty
        ? tenant.name.trim()[0].toUpperCase()
        : '?';

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Center(
        child: ScaleTransition(
          scale: _scaleAnim,
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              constraints: const BoxConstraints(maxWidth: 365),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: AppColors.danger.withValues(alpha: 0.22),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.18),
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
                    // 1. Soft Rose-Pearl Animated Header
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            p.dangerSoftBg,
                            p.surface,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, _) {
                          final angle = _pulseController.value * 2 * math.pi;
                          final pulse = 0.5 + 0.5 * math.sin(angle);
                          final wobble = math.sin(angle * 2) * 0.08;

                          return Center(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Soft expanding rose halo ring
                                Container(
                                  width: 78 + pulse * 10,
                                  height: 78 + pulse * 10,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.danger.withValues(
                                      alpha: 0.08 + (1 - pulse) * 0.08,
                                    ),
                                  ),
                                ),
                                // Cushioned pearl-white trash medallion
                                Transform.rotate(
                                  angle: wobble,
                                  child: Container(
                                    width: 62,
                                    height: 62,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          p.surface,
                                          p.dangerSoftBg.withValues(alpha: 0.7),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      border: Border.all(
                                        color: p.surface,
                                        width: 2.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.danger
                                              .withValues(alpha: 0.22),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.delete_forever_rounded,
                                      color: AppColors.danger,
                                      size: 31,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    // 2. Body Content
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                      child: Column(
                        children: [
                          Text(
                            l10n.deleteDialogTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18.5,
                              fontWeight: FontWeight.w800,
                              color: p.textPrimary,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.deleteDialogWarning,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: p.textSecondary,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 15),

                          // Tenant Summary Card (Recessed Slate Pocket)
                          Container(
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: p.surfaceElevated,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: p.border,
                                width: 1.1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        gradient: AppColors.appBarGradient,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: Text(
                                          initial,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 11),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  tenant.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 14.5,
                                                    color: p.textPrimary,
                                                  ),
                                                ),
                                              ),
                                              if (tenant
                                                  .roomNumber.isNotEmpty) ...[
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 7,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: p.roomTagBg,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            7),
                                                  ),
                                                  child: Text(
                                                    tenant.roomNumber,
                                                    style: TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: p.roomTagText,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            l10n.roomJoinedShort(
                                              BillingCycleHelper.formatDate(
                                                  tenant.checkInDate),
                                            ),
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: p.textSecondary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 11),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildAmountChip(
                                        context: context,
                                        label: l10n.paidChipLabel,
                                        amount:
                                            '₹${tenant.paidAmount.toStringAsFixed(0)}',
                                        color: p.successOnSoft,
                                        bgColor: p.successSoftBg,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _buildAmountChip(
                                        context: context,
                                        label: l10n.dueChipLabel,
                                        amount: '₹${due.toStringAsFixed(0)}',
                                        color: hasDue
                                            ? p.dangerOnSoft
                                            : p.successOnSoft,
                                        bgColor: hasDue
                                            ? p.dangerSoftBg
                                            : p.successSoftBg,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          if (hasDue) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: p.warningSoftBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      AppColors.warning.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.warning_amber_rounded,
                                    color: p.warningOnSoft,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      l10n.dueRemainingAlert(due),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.warningOnSoft,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 18),

                          // 3. Tactile Action Buttons
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    Navigator.pop(context);
                                  },
                                  child: Container(
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: p.surfaceMuted,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: p.border,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        l10n.noCancelButton,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                          color: p.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () {
                                    HapticFeedback.mediumImpact();
                                    widget.onConfirmDelete();
                                  },
                                  child: Container(
                                    height: 46,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFEF4444),
                                          Color(0xFFDC2626),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.danger
                                              .withValues(alpha: 0.30),
                                          blurRadius: 12,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.delete_outline_rounded,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            widget.isCheckout
                                                ? l10n.checkoutButton
                                                : l10n.yesDeleteButton,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                              color: Colors.white,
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

  Widget _buildAmountChip({
    required BuildContext context,
    required String label,
    required String amount,
    required Color color,
    required Color bgColor,
  }) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: p.textSecondary,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              amount,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
