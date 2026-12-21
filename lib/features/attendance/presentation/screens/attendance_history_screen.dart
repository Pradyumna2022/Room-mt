import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/features/business/data/models/business_type.dart';
import 'package:rentmt/features/tenants/data/models/tenant_model.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_bloc.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_event.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_state.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  final String tenantId;
  final BusinessType businessType;

  const AttendanceHistoryScreen({
    super.key,
    required this.tenantId,
    required this.businessType,
  });

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month, 1);
  }

  String _dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _statusLabel(BuildContext context, String status, {bool listen = true}) {
    final l10n = listen ? context.l10n : context.readL10n;
    switch (status) {
      case 'full':
        return widget.businessType == BusinessType.labour
            ? l10n.fullDayBadge
            : l10n.presentBadge;
      case 'half':
        return l10n.halfDayBadge;
      default:
        return l10n.absentBadge;
    }
  }

  String _nextStatus(String current) {
    if (widget.businessType == BusinessType.labour) {
      if (current == 'absent') return 'full';
      if (current == 'full') return 'half';
      return 'absent';
    }
    return current == 'full' ? 'absent' : 'full';
  }

  String _statusForDate(TenantModel item, DateTime date) {
    final key = _dateKey(date);
    final logged = item.attendanceLog[key];
    if (logged == 'full' || logged == 'half' || logged == 'absent') {
      return logged!;
    }
    return item.lastAttendanceDate == key ? 'full' : 'absent';
  }

  Future<void> _onDayTap(TenantModel item, DateTime date) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final joinDay = DateTime(
      item.checkInDate.year,
      item.checkInDate.month,
      item.checkInDate.day,
    );
    if (date.isAfter(today) || date.isBefore(joinDay)) return;

    HapticFeedback.selectionClick();
    final l10n = context.readL10n;
    final p = context.palette;

    final currentStatus = _statusForDate(item, date);
    final targetStatus = _nextStatus(currentStatus);
    final formattedDate = DateFormat('d MMM yyyy').format(date);
    final fromLabel = _statusLabel(context, currentStatus, listen: false);
    final toLabel = _statusLabel(context, targetStatus, listen: false);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.confirmAttendanceChangeTitle,
          style: TextStyle(
            color: p.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 17,
          ),
        ),
        content: Text(
          l10n.confirmAttendanceChangeDesc(
            formattedDate,
            fromLabel,
            toLabel,
          ),
          style: TextStyle(color: p.textSecondary, fontSize: 13.5, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.cancel,
              style: TextStyle(color: p.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: targetStatus == 'full'
                  ? AppColors.success
                  : targetStatus == 'half'
                      ? AppColors.warning
                      : AppColors.danger,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.confirmButton,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final key = _dateKey(date);
    final nextLog = Map<String, String>.from(item.attendanceLog);
    if (targetStatus == 'absent') {
      nextLog.remove(key);
    } else {
      nextLog[key] = targetStatus;
    }

    final isToday = key == TenantModel.todayKey();
    final updated = item.copyWith(
      attendanceLog: nextLog,
      lastAttendanceDate: isToday
          ? (targetStatus == 'absent' ? '' : key)
          : item.lastAttendanceDate,
    );

    context.read<TenantBloc>().add(UpdateTenantEvent(updated));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final isDark = context.isDark;
    final accent = widget.businessType.accentColor;

    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, state) {
        TenantModel? item;
        if (state is TenantLoaded) {
          for (final t in state.tenants) {
            if (t.id == widget.tenantId) {
              item = t;
              break;
            }
          }
        }

        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final joinDay = item != null
            ? DateTime(
                item.checkInDate.year,
                item.checkInDate.month,
                item.checkInDate.day,
              )
            : today;
        final isAtJoinMonth = item != null &&
            _visibleMonth.year == joinDay.year &&
            _visibleMonth.month == joinDay.month;
        final isBeforeJoinMonth = item != null &&
            (_visibleMonth.year < joinDay.year ||
                (_visibleMonth.year == joinDay.year &&
                    _visibleMonth.month < joinDay.month));
        final daysInMonth =
            DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
        final firstWeekdayOffset =
            DateTime(_visibleMonth.year, _visibleMonth.month, 1).weekday - 1;

        int presentCount = 0;
        int halfCount = 0;
        int absentCount = 0;
        if (item != null) {
          for (int day = 1; day <= daysInMonth; day++) {
            final d = DateTime(_visibleMonth.year, _visibleMonth.month, day);
            if (d.isAfter(today) || d.isBefore(joinDay)) continue;
            final s = _statusForDate(item, d);
            if (s == 'full') {
              presentCount++;
            } else if (s == 'half') {
              halfCount++;
            } else {
              absentCount++;
            }
          }
        }

        final subtitleParts = <String>[];
        if (item != null && item.roomNumber.isNotEmpty) {
          subtitleParts.add(item.roomNumber);
        }
        if (item != null && item.shift.isNotEmpty) {
          subtitleParts.add(l10n.shiftLocalized(item.shift));
        }

        return Scaffold(
          backgroundColor: p.background,
          appBar: AppBar(
            backgroundColor: p.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 1,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: p.textPrimary,
                size: 19,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item?.name ?? l10n.attendanceHistoryTitle,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 17.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitleParts.isNotEmpty
                      ? '${l10n.attendanceHistoryTitle} • ${subtitleParts.join(' • ')}'
                      : l10n.attendanceHistoryTitle,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          body: item == null
              ? Center(
                  child: CircularProgressIndicator(color: accent),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Month Switcher
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: p.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.chevron_left_rounded,
                              color: (isAtJoinMonth || isBeforeJoinMonth)
                                  ? p.textMuted.withValues(alpha: 0.4)
                                  : p.textPrimary,
                            ),
                            onPressed: (isAtJoinMonth || isBeforeJoinMonth)
                                ? null
                                : () => setState(() {
                                      _visibleMonth = DateTime(
                                        _visibleMonth.year,
                                        _visibleMonth.month - 1,
                                        1,
                                      );
                                    }),
                          ),
                          Text(
                            DateFormat('MMMM yyyy').format(_visibleMonth),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: p.textPrimary,
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.chevron_right_rounded,
                              color: p.textPrimary,
                            ),
                            onPressed: (_visibleMonth.year == now.year &&
                                    _visibleMonth.month == now.month)
                                ? null
                                : () => setState(() {
                                      _visibleMonth = DateTime(
                                        _visibleMonth.year,
                                        _visibleMonth.month + 1,
                                        1,
                                      );
                                    }),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Summary Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatPill(
                            p: p,
                            bg: p.successSoftBg,
                            fg: p.successOnSoft,
                            label: l10n.presentDaysLabel,
                            value: '$presentCount',
                          ),
                        ),
                        if (widget.businessType == BusinessType.labour) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildStatPill(
                              p: p,
                              bg: p.warningSoftBg,
                              fg: p.warningOnSoft,
                              label: l10n.halfDaysLabel,
                              value: '$halfCount',
                            ),
                          ),
                        ],
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildStatPill(
                            p: p,
                            bg: p.dangerSoftBg,
                            fg: p.dangerOnSoft,
                            label: l10n.absentDaysLabel,
                            value: '$absentCount',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Calendar Grid Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: p.border),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                                .map(
                                  (d) => Expanded(
                                    child: Center(
                                      child: Text(
                                        d,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: p.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 10),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              crossAxisSpacing: 6,
                              mainAxisSpacing: 6,
                            ),
                            itemCount: firstWeekdayOffset + daysInMonth,
                            itemBuilder: (context, index) {
                              if (index < firstWeekdayOffset) {
                                return const SizedBox.shrink();
                              }
                              final day = index - firstWeekdayOffset + 1;
                              final date = DateTime(
                                _visibleMonth.year,
                                _visibleMonth.month,
                                day,
                              );
                              final isFuture = date.isAfter(today);
                              final isBeforeJoin = date.isBefore(joinDay);
                              final isDisabled = isFuture || isBeforeJoin;
                              final isToday = date.year == today.year &&
                                  date.month == today.month &&
                                  date.day == today.day;
                              final status = _statusForDate(item!, date);

                              Color bg;
                              Color fg;
                              if (isDisabled) {
                                bg = Colors.transparent;
                                fg = p.textMuted.withValues(alpha: 0.35);
                              } else if (status == 'full') {
                                bg = AppColors.success;
                                fg = Colors.white;
                              } else if (status == 'half') {
                                bg = AppColors.warning;
                                fg = Colors.white;
                              } else {
                                bg = isDark
                                    ? p.dangerSoftBg.withValues(alpha: 0.55)
                                    : p.dangerSoftBg;
                                fg = p.dangerOnSoft;
                              }

                              return InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: isDisabled
                                    ? null
                                    : () => _onDayTap(item!, date),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(10),
                                    border: isToday
                                        ? Border.all(
                                            color: isDark
                                                ? Colors.white
                                                : accent,
                                            width: 2.2,
                                          )
                                        : null,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$day',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isToday || status != 'absent'
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: fg,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Subtle Help Note
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.touch_app_rounded,
                          size: 15,
                          color: p.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l10n.tapDateToEditHint,
                            style: TextStyle(
                              fontSize: 12,
                              color: p.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildStatPill({
    required AppThemePalette p,
    required Color bg,
    required Color fg,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: fg,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
