import 'dart:async';
import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/core/services/connectivity_service.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/core/utils/billing_cycle_helper.dart';
import 'package:rentmt/features/settings/presentation/screens/settings_screen.dart';
import 'package:rentmt/features/dashboard/presentation/widgets/premium_dashboard_app_bar.dart';
import 'package:rentmt/features/attendance/presentation/screens/attendance_history_screen.dart';
import 'package:rentmt/features/access/data/models/device_access_model.dart';
import 'package:rentmt/features/access/presentation/bloc/access_bloc.dart';
import 'package:rentmt/features/access/presentation/bloc/access_state.dart';
import 'package:rentmt/features/billing/presentation/widgets/collect_rent_dialog.dart';
import 'package:rentmt/features/business/data/models/business_type.dart';
import 'package:rentmt/features/business/presentation/bloc/business_bloc.dart';
import 'package:rentmt/features/tenants/data/models/tenant_model.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_bloc.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_event.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_state.dart';
import 'package:rentmt/features/tenants/presentation/screens/add_edit_tenant_screen.dart';
import 'package:rentmt/features/tenants/presentation/widgets/delete_tenant_dialog.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All'; // 'All', 'Paid This Month', 'Pending', 'Due 30d'
  int _currentPage = 1;
  static const int _pageSize = 10;

  bool _isOnline = true;
  StreamSubscription<bool>? _connectivitySub;

  @override
  void initState() {
    super.initState();
    _isOnline = ConnectivityService().isOnline;
    _connectivitySub = ConnectivityService().onConnectivityChanged.listen((online) {
      if (mounted) {
        setState(() {
          _isOnline = online;
        });
      }
    });
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _currentPage = 1;
    });
  }

  void _applyRoomSearch(String roomName) {
    setState(() {
      _searchController.text = roomName;
      _searchQuery = roomName.toLowerCase().trim();
      _currentPage = 1;
    });
  }

  double _getEffectiveDue(TenantModel t) {
    if (t.businessType == 'hotel') {
      return t.hotelBalanceDue;
    }
    if (t.monthlyRent > 0) {
      return (t.monthlyRent - t.paidAmount).clamp(0.0, 999999.0);
    }
    return t.dueAmount;
  }

  bool _isFullPaid(TenantModel t) {
    return _getEffectiveDue(t) <= 0 && t.paidAmount > 0;
  }

  BusinessType _currentBusinessType(BuildContext context) {
    final s = context.watch<BusinessBloc>().state;
    return s is BusinessSelected ? s.type : BusinessType.roomPg;
  }

  List<TenantModel> _tenantsForBusiness(
    List<TenantModel> all,
    BusinessType type,
  ) {
    return all.where((t) => t.businessType == type.storageKey).toList();
  }

  void _setAttendance(BuildContext context, TenantModel item, String status) {
    HapticFeedback.selectionClick();
    context.read<TenantBloc>().add(
          UpdateTenantEvent(item.withAttendanceToday(status)),
        );
  }

  void _toggleAttendance(BuildContext context, TenantModel item) {
    final current = item.todayAttendance;
    final nextStatus = current == 'absent'
        ? 'full'
        : current == 'full'
            ? 'half'
            : 'absent';
    _setAttendance(context, item, nextStatus);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final businessType = _currentBusinessType(context);
    final user = FirebaseAuth.instance.currentUser;
    final ownerName = (user?.displayName != null && user!.displayName!.isNotEmpty)
        ? user.displayName!
        : 'Pradyumn';

    final firstName = ownerName.trim().split(' ').first;
    final roleLabel = businessType == BusinessType.gym
        ? l10n.gymManagerSubtitle
        : businessType == BusinessType.library
            ? l10n.libraryManagerSubtitle
            : businessType == BusinessType.labour
                ? l10n.labourManagerSubtitle
                : businessType == BusinessType.hotel
                    ? l10n.hotelManagerSubtitle
                    : l10n.kirayedarRegister;

    return Scaffold(
      backgroundColor: p.background,
      appBar: PremiumDashboardAppBar(
        greetingText: l10n.hiUser(firstName),
        firstName: firstName,
        photoUrl: user?.photoURL,
        isOnline: _isOnline,
        businessType: businessType,
        roleLabel: roleLabel,
        switchBusinessTooltip: l10n.switchBusinessTooltip,
        settingsTooltip: l10n.settingsTooltip,
        onSwitchBusiness: () =>
            context.read<BusinessBloc>().add(OpenBusinessSwitcherEvent()),
        onOpenSettings: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          );
        },
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: businessType.accentColor.withValues(alpha: 0.36),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          elevation: 0,
          highlightElevation: 2,
          backgroundColor: businessType.accentColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          icon: const Icon(Icons.person_add_alt_1_rounded, size: 22),
          label: Text(
            businessType == BusinessType.gym
                ? l10n.newMemberFab
                : businessType == BusinessType.library
                    ? l10n.newStudentFab
                    : businessType == BusinessType.labour
                        ? l10n.newLabourFab
                        : businessType == BusinessType.hotel
                            ? l10n.newBookingFab
                            : l10n.newTenantFab,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.1,
            ),
          ),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddEditTenantScreen()),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Offline Mode Banner
            if (!_isOnline) ...[
              _buildOfflineBanner(),
              const SizedBox(height: 12),
            ],

            // 7-Day Demo Trial Banner (hidden automatically once device is approved)
            _buildTrialStatusBanner(),

            // 4 Summary Metric Cards (2x2 Grid)
            _buildMetricsOverview(context),
            const SizedBox(height: 14),

            // 30-Day Rent Cycle Expiry Alerts
            _buildDueAlertsSection(context),

            // Modern Search Bar (Name, Phone, Room)
            _buildSearchBar(),
            const SizedBox(height: 12),

            // Focused Filter Chips Bar
            _buildFilterChipsBar(),
            const SizedBox(height: 16),

            // Kirayedar / Member / Student Section Header
            BlocBuilder<TenantBloc, TenantState>(
              builder: (context, state) {
                final count = state is TenantLoaded
                    ? _tenantsForBusiness(state.tenants, businessType).length
                    : 0;
                return Row(
                  children: [
                    Text(
                      businessType == BusinessType.gym
                          ? l10n.memberListTitle
                          : businessType == BusinessType.library
                              ? l10n.studentListTitle
                              : businessType == BusinessType.labour
                                  ? l10n.labourListTitle
                                  : businessType == BusinessType.hotel
                                      ? l10n.bookingsListTitle
                                      : l10n.tenantListTitle,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: p.primarySoftBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: p.primaryOnSoft,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),

            // Kirayedar Paginated List
            _buildKirayedarList(context),
            const SizedBox(height: 76), // Bottom padding for FAB
          ],
        ),
      ),
    );
  }

  Widget _buildTrialStatusBanner() {
    return BlocBuilder<AccessBloc, AccessState>(
      builder: (context, state) {
        if (state is! AccessResolved) return const SizedBox.shrink();
        final access = state.access;
        if (access.status != DeviceAccessStatus.trialActive) {
          return const SizedBox.shrink();
        }
        final daysLeft = access.trialDaysRemaining;
        final p = context.palette;
        final isDark = context.isDark;
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                p.cardGradientStart,
                isDark ? p.surfaceElevated : const Color(0xFFF2F6FF),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? p.border : Colors.white.withValues(alpha: 0.95),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: p.topHighlightShadow,
                blurRadius: 8,
                offset: const Offset(-3, -3),
              ),
              BoxShadow(
                color: isDark
                    ? p.bottomDepthShadow
                    : AppColors.primary.withValues(alpha: 0.14),
                blurRadius: 14,
                offset: const Offset(4, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              _RecessedCushionTray(
                borderRadius: 12,
                padding: const EdgeInsets.all(7),
                shadowDepth: 6,
                tintColor: p.primarySoftBg.withValues(alpha: 0.8),
                innerShadowColor: AppColors.primary.withValues(alpha: 0.25),
                child: Icon(
                  Icons.timer_outlined,
                  color: p.primaryOnSoft,
                  size: 17,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.trialDaysLeft(daysLeft),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: p.primaryOnSoft,
                  ),
                ),
              ),
              _RecessedCushionTray(
                borderRadius: 10,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                shadowDepth: 5,
                tintColor: p.recessedTintNeutral,
                innerShadowColor: p.recessedShadowNeutral,
                child: Text(
                  access.deviceId.length > 8
                      ? 'ID: ${access.deviceId.substring(0, 8)}'
                      : 'ID: ${access.deviceId}',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: p.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOfflineBanner() {
    final p = context.palette;
    final isDark = context.isDark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            p.cardGradientStart,
            isDark ? const Color(0xFF231B0B) : const Color(0xFFFFFAEE),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.warning.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.95),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: p.topHighlightShadow,
            blurRadius: 8,
            offset: const Offset(-3, -3),
          ),
          BoxShadow(
            color: isDark
                ? p.bottomDepthShadow
                : const Color(0xFFD9B878).withValues(alpha: 0.30),
            blurRadius: 14,
            offset: const Offset(4, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          _RecessedCushionTray(
            borderRadius: 12,
            padding: const EdgeInsets.all(8),
            shadowDepth: 6,
            tintColor: p.warningSoftBg,
            innerShadowColor: AppColors.warning.withValues(alpha: 0.32),
            child: Icon(
              Icons.cloud_off_rounded,
              color: p.warningOnSoft,
              size: 19,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _RecessedCushionTray(
              borderRadius: 13,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shadowDepth: 6,
              tintColor: p.recessedTintWarning,
              innerShadowColor: p.recessedShadowWarning,
              child: Text(
                context.l10n.offlineBannerText,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: p.warningOnSoft,
                  height: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    final p = context.palette;
    final businessType = _currentBusinessType(context);
    final hint = businessType == BusinessType.gym
        ? context.l10n.searchMemberHint
        : businessType == BusinessType.library
            ? context.l10n.searchStudentHint
            : businessType == BusinessType.labour
                ? context.l10n.searchLabourHint
                : businessType == BusinessType.hotel
                    ? context.l10n.searchHotelHint
                    : context.l10n.searchHint;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: TextStyle(
          fontSize: 14,
          color: p.textPrimary,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(fontSize: 13, color: p.textMuted),
          prefixIcon: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                color: p.primarySoftBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.search_rounded, size: 19, color: p.primaryOnSoft),
            ),
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.cancel_rounded, size: 19, color: p.textSecondary),
                  tooltip: context.l10n.clearSearchTooltip,
                  onPressed: _clearSearch,
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: InputBorder.none,
        ),
        onChanged: (val) {
          setState(() {
            _searchQuery = val.toLowerCase().trim();
            _currentPage = 1;
          });
        },
      ),
    );
  }

  Widget _buildFilterChipsBar() {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, state) {
        final businessType = _currentBusinessType(context);
        final tenants = state is TenantLoaded
            ? _tenantsForBusiness(state.tenants, businessType)
            : <TenantModel>[];
        final allCount = tenants.length;
        final fullPaidCount = tenants.where(_isFullPaid).length;
        final pendingCount = tenants.where((t) => !_isFullPaid(t)).length;
        final dueSoonCount = tenants.where((t) {
          final expiry = BillingCycleHelper.getCycleExpiryStatus(t.nextDueDate);
          return expiry == CycleExpiryStatus.endingSoon ||
              expiry == CycleExpiryStatus.expired;
        }).length;
        final presentCount =
            tenants.where((t) => t.todayAttendance == 'full').length;
        final halfCount =
            tenants.where((t) => t.todayAttendance == 'half').length;
        final absentCount =
            tenants.where((t) => t.todayAttendance == 'absent').length;

        final l10n = context.l10n;
        final accent = businessType.accentColor;

        final List<Map<String, Object>> filters;
        switch (businessType) {
          case BusinessType.library:
            filters = [
              {'key': 'All', 'label': l10n.filterAll(allCount), 'icon': Icons.people_alt_rounded},
              {'key': 'Present', 'label': l10n.filterPresent(presentCount), 'icon': Icons.check_circle_rounded},
              {'key': 'Absent', 'label': l10n.filterAbsent(absentCount), 'icon': Icons.cancel_rounded},
              {'key': 'Pending', 'label': l10n.filterPendingFee(pendingCount), 'icon': Icons.pending_actions_rounded},
            ];
            break;
          case BusinessType.gym:
            filters = [
              {'key': 'All', 'label': l10n.filterAll(allCount), 'icon': Icons.people_alt_rounded},
              {'key': 'Present', 'label': l10n.filterPresent(presentCount), 'icon': Icons.check_circle_rounded},
              {'key': 'Pending', 'label': l10n.filterPendingFee(pendingCount), 'icon': Icons.pending_actions_rounded},
              {'key': 'Due 30d', 'label': l10n.filterExpiring(dueSoonCount), 'icon': Icons.alarm_rounded},
            ];
            break;
          case BusinessType.labour:
            filters = [
              {'key': 'All', 'label': l10n.filterAll(allCount), 'icon': Icons.engineering_rounded},
              {'key': 'Present', 'label': l10n.filterFullDay(presentCount), 'icon': Icons.check_circle_rounded},
              {'key': 'Half Day', 'label': l10n.filterHalfDay(halfCount), 'icon': Icons.timelapse_rounded},
              {'key': 'Absent', 'label': l10n.filterAbsent(absentCount), 'icon': Icons.cancel_rounded},
            ];
            break;
          case BusinessType.roomPg:
            filters = [
              {'key': 'All', 'label': l10n.filterAll(allCount), 'icon': Icons.people_alt_rounded},
              {'key': 'Paid This Month', 'label': l10n.filterFullPaid(fullPaidCount), 'icon': Icons.check_circle_rounded},
              {'key': 'Pending', 'label': l10n.filterPending(pendingCount), 'icon': Icons.pending_actions_rounded},
              {'key': 'Due 30d', 'label': l10n.filterDueSoon(dueSoonCount), 'icon': Icons.alarm_rounded},
            ];
            break;
          case BusinessType.hotel:
            final checkedInCount = tenants
                .where((t) => t.bookingStatus == 'checked_in')
                .length;
            final bookedCount =
                tenants.where((t) => t.bookingStatus == 'booked').length;
            filters = [
              {'key': 'All', 'label': l10n.filterAll(allCount), 'icon': Icons.hotel_rounded},
              {'key': 'Checked In', 'label': l10n.filterCheckedIn(checkedInCount), 'icon': Icons.login_rounded},
              {'key': 'Booked', 'label': l10n.filterBooked(bookedCount), 'icon': Icons.event_available_rounded},
              {'key': 'Pending', 'label': l10n.filterPendingFee(pendingCount), 'icon': Icons.pending_actions_rounded},
            ];
            break;
        }

        Widget buildFilterPill(Map<String, Object> f) {
          final p = context.palette;
          final key = f['key'] as String;
          final isSelected = _selectedFilter == key;
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                setState(() {
                  _selectedFilter = key;
                  _currentPage = 1;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? accent : p.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? accent : p.border,
                    width: isSelected ? 1.5 : 1.1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.28),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      f['icon'] as IconData,
                      size: 16,
                      color: isSelected ? Colors.white : p.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        f['label'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          color: isSelected ? Colors.white : p.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Column(
          children: [
            Row(
              children: [
                buildFilterPill(filters[0]),
                const SizedBox(width: 8),
                buildFilterPill(filters[1]),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                buildFilterPill(filters[2]),
                const SizedBox(width: 8),
                buildFilterPill(filters[3]),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricsOverview(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, tenantState) {
        final businessType = _currentBusinessType(context);
        double totalCollected = 0.0;
        double totalDue = 0.0;

        if (tenantState is TenantLoaded) {
          final scoped =
              _tenantsForBusiness(tenantState.tenants, businessType);
          for (final t in scoped) {
            if (businessType == BusinessType.labour) {
              totalCollected += t.paidAmount;
              totalDue += t.labourBalanceDue;
            } else if (businessType == BusinessType.hotel) {
              totalCollected += t.paidAmount;
              totalDue += t.hotelBalanceDue;
            } else {
              totalCollected += t.paidAmount;
              totalDue += _getEffectiveDue(t);
            }
          }
        }

        return Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: businessType == BusinessType.labour
                    ? l10n.metricTotalAdvanceTitle
                    : businessType == BusinessType.hotel
                        ? l10n.metricHotelAdvanceTitle
                        : l10n.metricCollectedTitle,
                value: '₹${totalCollected.toStringAsFixed(0)}',
                subtitle: l10n.metricCollectedSub,
                icon: Icons.account_balance_wallet_outlined,
                iconBg: p.successSoftBg,
                iconColor: p.successOnSoft,
                valueColor: p.successOnSoft,
                isHighlighted: _selectedFilter == 'Paid This Month',
                onTap: () => setState(() {
                  _selectedFilter = 'Paid This Month';
                  _currentPage = 1;
                }),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                title: businessType == BusinessType.labour
                    ? l10n.metricTotalPayableTitle
                    : businessType == BusinessType.hotel
                        ? l10n.metricHotelDueTitle
                        : l10n.metricTotalDueTitle,
                value: '₹${totalDue.toStringAsFixed(0)}',
                subtitle: l10n.metricTotalDueSub,
                icon: Icons.currency_rupee_rounded,
                iconBg: p.dangerSoftBg,
                iconColor: p.dangerOnSoft,
                valueColor: totalDue > 0 ? p.dangerOnSoft : p.textPrimary,
                isHighlighted: _selectedFilter == 'Pending',
                onTap: () => setState(() {
                  _selectedFilter = 'Pending';
                  _currentPage = 1;
                }),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    Color? valueColor,
    bool isHighlighted = false,
    VoidCallback? onTap,
  }) {
    final p = context.palette;
    final isDark = context.isDark;
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              p.cardGradientStart,
              isHighlighted
                  ? iconBg.withValues(alpha: isDark ? 0.55 : 0.45)
                  : p.cardGradientEnd,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isHighlighted
                ? iconColor.withValues(alpha: 0.50)
                : (isDark ? p.border : Colors.white.withValues(alpha: 0.95)),
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color: p.topHighlightShadow,
              blurRadius: 10,
              offset: const Offset(-4, -4),
            ),
            BoxShadow(
              color: isDark
                  ? p.bottomDepthShadow
                  : (isHighlighted ? iconColor : const Color(0xFFC2CEE0))
                      .withValues(alpha: isHighlighted ? 0.26 : 0.65),
              blurRadius: 16,
              offset: const Offset(5, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _RecessedCushionTray(
                  borderRadius: 13,
                  padding: const EdgeInsets.all(8),
                  shadowDepth: 7,
                  tintColor: iconBg.withValues(alpha: 0.78),
                  innerShadowColor: iconColor.withValues(alpha: 0.26),
                  child: Icon(icon, color: iconColor, size: 19),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                ),
                if (isHighlighted)
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      color: iconColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: iconColor.withValues(alpha: 0.45),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            _RecessedCushionTray(
              borderRadius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              shadowDepth: 8,
              tintColor: isHighlighted
                  ? iconBg.withValues(alpha: isDark ? 0.45 : 0.48)
                  : p.recessedTintNeutral,
              innerShadowColor: isHighlighted
                  ? iconColor.withValues(alpha: 0.25)
                  : p.recessedShadowNeutral,
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: valueColor ?? p.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: p.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDueAlertsSection(BuildContext context) {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, state) {
        if (state is! TenantLoaded) return const SizedBox.shrink();

        final businessType = _currentBusinessType(context);
        final scoped = _tenantsForBusiness(state.tenants, businessType);
        final overdue = scoped
            .where((t) =>
                BillingCycleHelper.getCycleExpiryStatus(t.nextDueDate) ==
                CycleExpiryStatus.expired)
            .toList();
        final dueSoon = scoped
            .where((t) =>
                BillingCycleHelper.getCycleExpiryStatus(t.nextDueDate) ==
                CycleExpiryStatus.endingSoon)
            .toList();
        final totalAlerts = overdue.length + dueSoon.length;

        if (totalAlerts == 0) return const SizedBox.shrink();

        final p = context.palette;
        final isDark = context.isDark;
        final alertItems = <Widget>[
          ...overdue.take(3).map((t) => _buildAlertTile(t, isOverdue: true)),
          ...dueSoon.take(3).map((t) => _buildAlertTile(t, isOverdue: false)),
        ];

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                p.cardGradientStart,
                isDark ? const Color(0xFF241B0A) : const Color(0xFFFFFAEE),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark
                  ? AppColors.warning.withValues(alpha: 0.35)
                  : Colors.white.withValues(alpha: 0.95),
              width: 1.6,
            ),
            boxShadow: [
              BoxShadow(
                color: p.topHighlightShadow,
                blurRadius: 10,
                offset: const Offset(-4, -4),
              ),
              BoxShadow(
                color: isDark
                    ? p.bottomDepthShadow
                    : const Color(0xFFD9B878).withValues(alpha: 0.34),
                blurRadius: 16,
                offset: const Offset(5, 7),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        _RecessedCushionTray(
                          borderRadius: 11,
                          padding: const EdgeInsets.all(7),
                          shadowDepth: 6,
                          tintColor: p.warningSoftBg,
                          innerShadowColor:
                              AppColors.warning.withValues(alpha: 0.32),
                          child: Icon(
                            Icons.alarm_rounded,
                            color: p.warningOnSoft,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Flexible(
                          child: Text(
                            context.l10n.rentExpiryAlertsTitle(totalAlerts),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: p.warningOnSoft,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => setState(() {
                      _selectedFilter = 'Due 30d';
                      _currentPage = 1;
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: p.primaryOnSoft.withValues(alpha: 0.25),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        context.l10n.seeAll,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: p.primaryOnSoft,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              _RecessedCushionTray(
                borderRadius: 15,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                shadowDepth: 8,
                tintColor: p.recessedTintWarning,
                innerShadowColor: p.recessedShadowWarning,
                child: Column(
                  children: [
                    for (int i = 0; i < alertItems.length; i++) ...[
                      alertItems[i],
                      if (i != alertItems.length - 1)
                        Divider(
                          height: 12,
                          thickness: 1,
                          color: AppColors.warning.withValues(alpha: 0.18),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlertTile(TenantModel kirayedar, {required bool isOverdue}) {
    final l10n = context.l10n;
    final p = context.palette;
    final days = BillingCycleHelper.getDaysRemaining(kirayedar.nextDueDate);
    final due = _getEffectiveDue(kirayedar);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kirayedar.roomNumber.isNotEmpty
                      ? '${kirayedar.name} (${kirayedar.roomNumber})'
                      : kirayedar.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                    color: p.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  isOverdue
                      ? l10n.alertOverdueSub(days.abs(), due)
                      : l10n.alertDueSoonSub(
                          days,
                          BillingCycleHelper.formatDate(kirayedar.nextDueDate),
                          due,
                        ),
                  style: TextStyle(
                    fontSize: 11,
                    color: isOverdue ? p.dangerOnSoft : p.warningOnSoft,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isOverdue
                  ? p.dangerSoftBg
                  : p.surface.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isOverdue
                    ? AppColors.danger.withValues(alpha: 0.3)
                    : AppColors.warning.withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              isOverdue
                  ? l10n.overdueBadge
                  : (days == 0 ? l10n.endingToday : l10n.daysLeftShort(days)),
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: isOverdue ? p.dangerOnSoft : p.warningOnSoft,
              ),
            ),
          ),
        ],
    );
  }

  Widget _buildKirayedarList(BuildContext context) {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, state) {
        if (state is TenantLoading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 36),
            child: Center(
              child: SizedBox(
                height: 26,
                width: 26,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          );
        }
        if (state is TenantError) {
          final p = context.palette;
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.dangerSoftBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: p.dangerOnSoft, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.errorPrefix(state.message),
                    style: TextStyle(fontSize: 12, color: p.dangerOnSoft),
                  ),
                ),
                TextButton(
                  onPressed: () => context.read<TenantBloc>().add(LoadTenants()),
                  child: Text(context.l10n.retry),
                ),
              ],
            ),
          );
        }
        if (state is TenantLoaded) {
          final businessType = _currentBusinessType(context);
          final scoped = _tenantsForBusiness(state.tenants, businessType);

          // 1. Search Query (Name, Phone, Room/Seat, Plan, Shift)
          List<TenantModel> filtered = scoped.where((t) {
            return t.name.toLowerCase().contains(_searchQuery) ||
                t.phone.contains(_searchQuery) ||
                t.roomNumber.toLowerCase().contains(_searchQuery) ||
                t.planDuration.toLowerCase().contains(_searchQuery) ||
                t.shift.toLowerCase().contains(_searchQuery);
          }).toList();

          // 2. Focused Mode-Specific Filter Tabs
          if (_selectedFilter == 'Paid This Month') {
            filtered = filtered.where(_isFullPaid).toList();
          } else if (_selectedFilter == 'Pending') {
            filtered = filtered.where((t) => !_isFullPaid(t)).toList();
          } else if (_selectedFilter == 'Present') {
            filtered =
                filtered.where((t) => t.todayAttendance == 'full').toList();
          } else if (_selectedFilter == 'Half Day') {
            filtered =
                filtered.where((t) => t.todayAttendance == 'half').toList();
          } else if (_selectedFilter == 'Absent') {
            filtered =
                filtered.where((t) => t.todayAttendance == 'absent').toList();
          } else if (_selectedFilter == 'Checked In') {
            filtered =
                filtered.where((t) => t.bookingStatus == 'checked_in').toList();
          } else if (_selectedFilter == 'Booked') {
            filtered =
                filtered.where((t) => t.bookingStatus == 'booked').toList();
          } else if (_selectedFilter == 'Due 30d') {
            filtered = filtered.where((t) {
              final expiry = BillingCycleHelper.getCycleExpiryStatus(t.nextDueDate);
              return expiry == CycleExpiryStatus.endingSoon ||
                  expiry == CycleExpiryStatus.expired;
            }).toList();
          }

          if (filtered.isEmpty) {
            final p = context.palette;
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.border),
              ),
              child: Column(
                children: [
                  Icon(Icons.person_search_outlined, size: 42, color: p.textMuted),
                  const SizedBox(height: 10),
                  Text(
                    _searchQuery.isEmpty && _selectedFilter == 'All'
                        ? (businessType == BusinessType.gym
                            ? context.l10n.noMembersAdded
                            : businessType == BusinessType.library
                                ? context.l10n.noStudentsAdded
                                : businessType == BusinessType.labour
                                    ? context.l10n.noLabourAdded
                                    : businessType == BusinessType.hotel
                                        ? context.l10n.noBookingsAdded
                                        : context.l10n.noTenantsAdded)
                        : context.l10n.noMatchingTenants,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _searchQuery.isEmpty && _selectedFilter == 'All'
                        ? context.l10n.tapButtonToAddFirst
                        : context.l10n.tryChangingSearchFilter,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: p.textSecondary),
                  ),
                  if (_searchQuery.isEmpty && _selectedFilter == 'All') ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: businessType.accentColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AddEditTenantScreen()),
                        );
                      },
                      icon: const Icon(Icons.person_add, size: 17),
                      label: Text(
                        businessType == BusinessType.gym
                            ? context.l10n.addFirstMember
                            : businessType == BusinessType.library
                                ? context.l10n.addFirstStudent
                                : businessType == BusinessType.labour
                                    ? context.l10n.addFirstLabour
                                    : businessType == BusinessType.hotel
                                        ? context.l10n.addFirstBooking
                                        : context.l10n.addFirstTenant,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }

          // 3. Pagination (10 per page)
          final totalItems = filtered.length;
          final totalPages = (totalItems / _pageSize).ceil();
          if (_currentPage > totalPages) {
            _currentPage = totalPages;
          }
          final startIndex = (_currentPage - 1) * _pageSize;
          final pagedList = filtered.skip(startIndex).take(_pageSize).toList();

          return Column(
            children: [
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: pagedList.length,
                itemBuilder: (context, index) {
                  final kirayedar = pagedList[index];
                  return _buildKirayedarCard(context, kirayedar);
                },
              ),
              if (totalItems > _pageSize) ...[
                const SizedBox(height: 12),
                _buildPaginationBar(totalItems, totalPages),
              ],
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildPaginationBar(int totalItems, int totalPages) {
    final p = context.palette;
    final startNum = (_currentPage - 1) * _pageSize + 1;
    final endNum = (_currentPage * _pageSize).clamp(1, totalItems);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            context.l10n.showingPage(startNum, endNum, totalItems),
            style: TextStyle(
              fontSize: 12,
              color: p.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                iconSize: 22,
                color: p.textPrimary,
                tooltip: context.l10n.prevPage,
                onPressed: _currentPage > 1
                    ? () => setState(() => _currentPage--)
                    : null,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: p.surfaceMuted,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$_currentPage / $totalPages',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: p.textPrimary,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                iconSize: 22,
                color: p.textPrimary,
                tooltip: context.l10n.nextPage,
                onPressed: _currentPage < totalPages
                    ? () => setState(() => _currentPage++)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKirayedarCard(BuildContext context, TenantModel kirayedar) {
    final l10n = context.l10n;
    final p = context.palette;
    final isDark = context.isDark;
    final expiryStatus = BillingCycleHelper.getCycleExpiryStatus(kirayedar.nextDueDate);
    final daysRemaining = BillingCycleHelper.getDaysRemaining(kirayedar.nextDueDate);

    final fullRent = kirayedar.monthlyRent;
    final paid = kirayedar.paidAmount;
    final due = _getEffectiveDue(kirayedar);
    final isFullPaid = fullRent > 0 ? due <= 0 : paid > 0;
    final progress = fullRent > 0 ? (paid / fullRent).clamp(0.0, 1.0) : (paid > 0 ? 1.0 : 0.0);

    // Cycle pill styling ("kiska room rent khatam hone wala hai")
    Color cycleBg;
    Color cycleTextColor;
    String cycleLabel;
    IconData cycleIcon;
    switch (expiryStatus) {
      case CycleExpiryStatus.expired:
        cycleBg = p.dangerSoftBg;
        cycleTextColor = p.dangerOnSoft;
        cycleLabel = l10n.daysOverdueShort(daysRemaining.abs());
        cycleIcon = Icons.warning_amber_rounded;
        break;
      case CycleExpiryStatus.endingSoon:
        cycleBg = p.warningSoftBg;
        cycleTextColor = p.warningOnSoft;
        cycleLabel = daysRemaining == 0
            ? l10n.endingToday
            : l10n.daysRemainingLabel(daysRemaining);
        cycleIcon = Icons.alarm_rounded;
        break;
      case CycleExpiryStatus.active:
        cycleBg = p.primarySoftBg;
        cycleTextColor = p.primaryOnSoft;
        cycleLabel = l10n.daysRemainingLabel(daysRemaining);
        cycleIcon = Icons.schedule_rounded;
        break;
    }

    final Color accentColor = expiryStatus == CycleExpiryStatus.expired
        ? AppColors.danger
        : (isFullPaid ? AppColors.success : AppColors.primary);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        // Cushioned Pillowy ("Gaddedar") Gradient
        gradient: LinearGradient(
          colors: [p.cardGradientStart, p.cardGradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: expiryStatus == CycleExpiryStatus.expired
              ? AppColors.danger.withValues(alpha: 0.45)
              : (isDark ? p.border : Colors.white.withValues(alpha: 0.92)),
          width: 1.5,
        ),
        boxShadow: [
          // Top-left bright pillow highlight
          BoxShadow(
            color: p.topHighlightShadow,
            blurRadius: 10,
            offset: const Offset(-4, -4),
          ),
          // Bottom-right soft cushioned elevation depth
          BoxShadow(
            color: p.bottomDepthShadow,
            blurRadius: 15,
            offset: const Offset(6, 7),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: (_currentBusinessType(context) == BusinessType.roomPg ||
                _currentBusinessType(context) == BusinessType.hotel)
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AttendanceHistoryScreen(
                      tenantId: kirayedar.id,
                      businessType: _currentBusinessType(context),
                    ),
                  ),
                );
              },
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Row: Cushioned Avatar + Name + Room Pill + Status Pill
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: LinearGradient(
                      colors: isFullPaid
                          ? [const Color(0xFF34D399), const Color(0xFF059669)]
                          : [const Color(0xFF3B82F6), const Color(0xFF1D4ED8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.28),
                        blurRadius: 10,
                        offset: const Offset(2, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    kirayedar.name.isNotEmpty ? kirayedar.name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              kirayedar.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                                letterSpacing: -0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (kirayedar.roomNumber.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => _applyRoomSearch(kirayedar.roomNumber),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: p.roomTagBg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: p.roomTagText.withValues(alpha: 0.28),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _currentBusinessType(context) ==
                                              BusinessType.library
                                          ? Icons.event_seat_rounded
                                          : _currentBusinessType(context) ==
                                                  BusinessType.gym
                                              ? Icons.fitness_center_rounded
                                              : Icons.meeting_room_rounded,
                                      size: 11.5,
                                      color: p.roomTagText,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      kirayedar.roomNumber,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: p.roomTagText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 12.5,
                            color: kirayedar.phone.isNotEmpty
                                ? p.textSecondary
                                : p.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              kirayedar.phone.isNotEmpty
                                  ? kirayedar.phone
                                  : l10n.phoneNotGiven,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: kirayedar.phone.isNotEmpty
                                    ? p.textSecondary
                                    : p.textMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (_currentBusinessType(context) ==
                                  BusinessType.roomPg &&
                              kirayedar.meterReading.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: p.warningSoftBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.warning.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.electric_bolt_rounded,
                                    size: 11,
                                    color: p.warningOnSoft,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${kirayedar.meterReading} ${l10n.unitLabel}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: p.warningOnSoft,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (_currentBusinessType(context) ==
                                  BusinessType.gym &&
                              kirayedar.planDuration.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: p.primarySoftBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                l10n.planLocalized(kirayedar.planDuration),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: p.primaryOnSoft,
                                ),
                              ),
                            ),
                          ],
                          if (_currentBusinessType(context) ==
                                  BusinessType.library &&
                              kirayedar.slotHours.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: p.primarySoftBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                l10n.hoursShort(kirayedar.slotHours),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: p.primaryOnSoft,
                                ),
                              ),
                            ),
                          ],
                          if (_currentBusinessType(context) ==
                                  BusinessType.hotel) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: p.primarySoftBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                l10n.nightsBadge(kirayedar.stayNights),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: p.primaryOnSoft,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: p.warningSoftBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                l10n.guestsBadge(kirayedar.guestCount),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: p.warningOnSoft,
                                ),
                              ),
                            ),
                          ],
                          if (_currentBusinessType(context) ==
                                  BusinessType.labour &&
                              kirayedar.monthlyRent > 0) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: p.primarySoftBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                l10n.perDayBadge(kirayedar.monthlyRent),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: p.primaryOnSoft,
                                ),
                              ),
                            ),
                          ],
                          if (_currentBusinessType(context) !=
                                  BusinessType.roomPg &&
                              kirayedar.shift.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: p.warningSoftBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                l10n.shiftLocalized(kirayedar.shift),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: p.warningOnSoft,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: cycleBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: cycleTextColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(cycleIcon, size: 12, color: cycleTextColor),
                      const SizedBox(width: 4),
                      Text(
                        _currentBusinessType(context) == BusinessType.hotel
                            ? l10n.bookingStatusLocalized(
                                kirayedar.bookingStatus,
                              )
                            : cycleLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: cycleTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 2. Unified "Daba Hua" (Recessed Sunken Cushion) Panel: Payment + Progress + Dates
            _RecessedCushionTray(
              tintColor: isFullPaid
                  ? p.recessedTintSuccess
                  : p.recessedTintNeutral,
              innerShadowColor: isFullPaid
                  ? p.recessedShadowSuccess
                  : p.recessedShadowNeutral,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Payment Summary Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _currentBusinessType(context) == BusinessType.labour
                              ? l10n.labourSummary(
                                  kirayedar.totalAttendanceDays,
                                  kirayedar.labourEarnedAmount,
                                  paid,
                                )
                              : _currentBusinessType(context) ==
                                      BusinessType.hotel
                                  ? l10n.hotelSummary(
                                      kirayedar.stayNights,
                                      kirayedar.hotelTotalBill,
                                      paid,
                                    )
                                  : fullRent > 0
                                      ? (due <= 0
                                          ? l10n.fullRentPaidSummary(fullRent)
                                          : l10n.partialRentSummary(
                                              fullRent,
                                              paid,
                                            ))
                                      : l10n.totalCollectedSoFar(paid),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: isFullPaid
                                ? p.successOnSoft
                                : p.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: isFullPaid
                              ? (isDark
                                  ? p.successSoftBg
                                  : Colors.white.withValues(alpha: 0.85))
                              : p.dangerSoftBg,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Text(
                          isFullPaid
                              ? l10n.fullPaidBadge
                              : l10n.dueBadgeAmount(due),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isFullPaid
                                ? p.successOnSoft
                                : p.dangerOnSoft,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Recessed Progress Track
                  if (fullRent > 0) ...[
                    const SizedBox(height: 9),
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: isDark
                            ? p.surfaceMuted
                            : Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: p.border.withValues(alpha: 0.7),
                          width: 0.6,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.transparent,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isFullPaid
                                ? AppColors.success
                                : (paid > 0 ? AppColors.primary : AppColors.danger),
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 11),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: p.border.withValues(alpha: 0.7),
                  ),
                  const SizedBox(height: 10),

                  // Dates Strip inside same recessed cushion
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        _buildInfoColumn(
                          l10n.roomArrivedDateCol,
                          BillingCycleHelper.formatDate(kirayedar.checkInDate),
                        ),
                        VerticalDivider(
                          width: 14,
                          thickness: 1,
                          color: p.border.withValues(alpha: 0.7),
                        ),
                        _buildInfoColumn(
                          _currentBusinessType(context) == BusinessType.hotel
                              ? l10n.checkOutDateLabel
                              : l10n.nextDueDateCol,
                          BillingCycleHelper.formatDate(
                            _currentBusinessType(context) == BusinessType.hotel &&
                                    kirayedar.checkOutDate != null
                                ? kirayedar.checkOutDate!
                                : kirayedar.nextDueDate,
                          ),
                          isAlert: expiryStatus == CycleExpiryStatus.expired ||
                              expiryStatus == CycleExpiryStatus.endingSoon,
                        ),
                        VerticalDivider(
                          width: 14,
                          thickness: 1,
                          color: p.border.withValues(alpha: 0.7),
                        ),
                        _buildInfoColumn(
                          l10n.lastPaidCol,
                          kirayedar.lastPaidDate != null
                              ? BillingCycleHelper.formatDate(kirayedar.lastPaidDate!)
                              : l10n.notPaidYet,
                          isSecondary: kirayedar.lastPaidDate != null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 3. Single Compact Action Row: [+ Paise (if due)], [Present / Absent], [Edit], [Delete]
            Row(
              children: [
                if (due > 0)
                  Flexible(
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF10B981), Color(0xFF059669)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.success.withValues(alpha: 0.34),
                            blurRadius: 10,
                            offset: const Offset(2, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        icon: const Icon(
                          Icons.add_circle_outline_rounded,
                          size: 16,
                        ),
                        label: Text(
                          l10n.addMoneyButton,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) =>
                                CollectRentDialog(tenant: kirayedar),
                          );
                        },
                      ),
                    ),
                  ),
                const Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_currentBusinessType(context) ==
                        BusinessType.hotel) ...[
                      InkWell(
                        borderRadius: BorderRadius.circular(11),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          final next = kirayedar.bookingStatus == 'checked_in'
                              ? 'checked_out'
                              : 'checked_in';
                          context.read<TenantBloc>().add(
                                UpdateTenantEvent(
                                  kirayedar.copyWith(bookingStatus: next),
                                ),
                              );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: kirayedar.bookingStatus == 'checked_in'
                                ? p.dangerSoftBg
                                : p.successSoftBg,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: kirayedar.bookingStatus == 'checked_in'
                                  ? AppColors.danger.withValues(alpha: 0.35)
                                  : AppColors.success.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                kirayedar.bookingStatus == 'checked_in'
                                    ? Icons.logout_rounded
                                    : Icons.login_rounded,
                                size: 15,
                                color: kirayedar.bookingStatus == 'checked_in'
                                    ? p.dangerOnSoft
                                    : p.successOnSoft,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                kirayedar.bookingStatus == 'checked_in'
                                    ? l10n.checkOutBtn
                                    : l10n.checkInBtn,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: kirayedar.bookingStatus == 'checked_in'
                                      ? p.dangerOnSoft
                                      : p.successOnSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (_currentBusinessType(context) == BusinessType.library ||
                        _currentBusinessType(context) == BusinessType.gym) ...[
                      Tooltip(
                        message: l10n.presentBadge,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(11),
                          onTap: () =>
                              _setAttendance(context, kirayedar, 'full'),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: kirayedar.todayAttendance == 'full'
                                  ? AppColors.success
                                  : p.surfaceMuted,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: kirayedar.todayAttendance == 'full'
                                    ? AppColors.success
                                    : p.border,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_rounded,
                                  size: 15,
                                  color: kirayedar.todayAttendance == 'full'
                                      ? Colors.white
                                      : p.textSecondary,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  'P',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w900,
                                    color: kirayedar.todayAttendance == 'full'
                                        ? Colors.white
                                        : p.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Tooltip(
                        message: l10n.absentBadge,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(11),
                          onTap: () =>
                              _setAttendance(context, kirayedar, 'absent'),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: kirayedar.todayAttendance == 'absent'
                                  ? AppColors.danger
                                  : p.surfaceMuted,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: kirayedar.todayAttendance == 'absent'
                                    ? AppColors.danger
                                    : p.border,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.close_rounded,
                                  size: 15,
                                  color: kirayedar.todayAttendance == 'absent'
                                      ? Colors.white
                                      : p.textSecondary,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  'A',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w900,
                                    color: kirayedar.todayAttendance == 'absent'
                                        ? Colors.white
                                        : p.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (_currentBusinessType(context) ==
                        BusinessType.labour) ...[
                      Tooltip(
                        message: l10n.attendanceTooltip,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _toggleAttendance(context, kirayedar),
                          child: Builder(
                            builder: (_) {
                              final att = kirayedar.todayAttendance;
                              final isFull = att == 'full';
                              final isHalf = att == 'half';
                              final bg = isFull
                                  ? p.successSoftBg
                                  : isHalf
                                      ? p.warningSoftBg
                                      : p.surfaceMuted;
                              final fg = isFull
                                  ? p.successOnSoft
                                  : isHalf
                                      ? p.warningOnSoft
                                      : p.textSecondary;
                              final borderColor = isFull
                                  ? AppColors.success.withValues(alpha: 0.45)
                                  : isHalf
                                      ? AppColors.warning.withValues(alpha: 0.5)
                                      : p.border;
                              final attIcon = isFull
                                  ? Icons.check_circle_rounded
                                  : isHalf
                                      ? Icons.timelapse_rounded
                                      : Icons.radio_button_unchecked_rounded;
                              final attLabel = isFull
                                  ? l10n.fullDayBadge
                                  : isHalf
                                      ? l10n.halfDayBadge
                                      : l10n.absentBadge;
                              return Container(
                                margin: const EdgeInsets.only(right: 9),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: borderColor),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(attIcon, size: 15, color: fg),
                                    const SizedBox(width: 4),
                                    Text(
                                      attLabel,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: fg,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                    // Cushioned Edit button
                    Container(
                      margin: const EdgeInsets.only(right: 9),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            p.cardGradientStart,
                            isDark
                                ? p.primarySoftBg.withValues(alpha: 0.5)
                                : const Color(0xFFEAF1FC),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.25),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: p.bottomDepthShadow,
                            blurRadius: 6,
                            offset: const Offset(2, 3),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: Icon(Icons.edit_outlined,
                            size: 18, color: p.primaryOnSoft),
                        tooltip: l10n.editTenantTooltip,
                        constraints:
                            const BoxConstraints(minWidth: 40, minHeight: 40),
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddEditTenantScreen(tenant: kirayedar),
                            ),
                          );
                        },
                      ),
                    ),

                    // Cushioned Delete button
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            p.cardGradientStart,
                            isDark
                                ? p.dangerSoftBg.withValues(alpha: 0.55)
                                : const Color(0xFFFEE2E2),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.danger.withValues(alpha: 0.28),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: p.bottomDepthShadow,
                            blurRadius: 6,
                            offset: const Offset(2, 3),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: Icon(Icons.delete_outline_rounded,
                            size: 18, color: p.dangerOnSoft),
                        tooltip: l10n.deleteTenantTooltip,
                        constraints:
                            const BoxConstraints(minWidth: 40, minHeight: 40),
                        padding: EdgeInsets.zero,
                        onPressed: () => _confirmDeleteKirayedar(context, kirayedar),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildInfoColumn(
    String label,
    String value, {
    bool isAlert = false,
    bool isSecondary = false,
  }) {
    final p = context.palette;
    Color valueColor = p.textPrimary;
    if (isAlert) valueColor = p.dangerOnSoft;
    if (isSecondary) valueColor = p.successOnSoft;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: p.textSecondary),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteKirayedar(BuildContext context, TenantModel kirayedar) {
    final due = _getEffectiveDue(kirayedar);
    final deletedMsg = context.readL10n.tenantDeletedSnack(kirayedar.name);
    DeleteTenantDialog.show(
      context: context,
      tenant: kirayedar,
      effectiveDue: due,
      onConfirmDelete: () {
        context.read<TenantBloc>().add(
              DeleteTenantEvent(tenantId: kirayedar.id, roomId: kirayedar.roomId),
            );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(deletedMsg),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            backgroundColor: AppColors.danger,
          ),
        );
      },
    );
  }
}

/// Recessed ("Daba Hua") Cushioned Inner Panel with realistic top-left inner shadow
/// and bottom-right bright highlight bevel.
class _RecessedCushionTray extends StatelessWidget {
  final Color tintColor;
  final Color innerShadowColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double shadowDepth;
  final Widget child;

  const _RecessedCushionTray({
    required this.tintColor,
    required this.innerShadowColor,
    this.borderRadius = 16,
    this.padding = const EdgeInsets.all(13),
    this.shadowDepth = 10,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final bevelColor = context.isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.92);
    return CustomPaint(
      painter: _RecessedCushionPainter(
        tintColor: tintColor,
        innerShadowColor: innerShadowColor,
        highlightBevelColor: bevelColor,
        borderRadius: borderRadius,
        shadowDepth: shadowDepth,
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

class _RecessedCushionPainter extends CustomPainter {
  final Color tintColor;
  final Color innerShadowColor;
  final Color highlightBevelColor;
  final double borderRadius;
  final double shadowDepth;

  const _RecessedCushionPainter({
    required this.tintColor,
    required this.innerShadowColor,
    required this.highlightBevelColor,
    this.borderRadius = 16,
    this.shadowDepth = 10,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    canvas.save();
    canvas.clipRRect(rrect);

    // 1. Soft recessed base fill
    canvas.drawRRect(rrect, Paint()..color = tintColor);

    // 2. Top inner shadow gradient (creates soft silky sunken depth)
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, shadowDepth),
      Paint()
        ..shader = LinearGradient(
          colors: [
            innerShadowColor.withValues(alpha: 0.44),
            innerShadowColor.withValues(alpha: 0.0),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, shadowDepth)),
    );

    // 3. Left inner shadow gradient
    canvas.drawRect(
      Rect.fromLTWH(0, 0, shadowDepth, size.height),
      Paint()
        ..shader = LinearGradient(
          colors: [
            innerShadowColor.withValues(alpha: 0.38),
            innerShadowColor.withValues(alpha: 0.0),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(Rect.fromLTWH(0, 0, shadowDepth, size.height)),
    );

    // 4. Bottom-right inner white light bevel
    canvas.drawRRect(
      rrect.shift(const Offset(-1, -1)),
      Paint()
        ..color = highlightBevelColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // 5. Crisp top-left recessed rim
    canvas.drawRRect(
      rrect.shift(const Offset(1, 1)),
      Paint()
        ..color = innerShadowColor.withValues(alpha: 0.36)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RecessedCushionPainter oldDelegate) =>
      oldDelegate.tintColor != tintColor ||
      oldDelegate.innerShadowColor != innerShadowColor ||
      oldDelegate.highlightBevelColor != highlightBevelColor ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.shadowDepth != shadowDepth;
}

/// Hyper-Liquid Morphing 3D Glass Capsule FAB with surface-tension corner wobble,
/// sloshing multi-layer ocean waves, swirling viscous blobs, bubbles, and jelly bounce.
class _CushionedAddTenantFab extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;

  const _CushionedAddTenantFab({
    required this.label,
    required this.onPressed,
  });

  @override
  State<_CushionedAddTenantFab> createState() => _CushionedAddTenantFabState();
}

class _CushionedAddTenantFabState extends State<_CushionedAddTenantFab>
    with TickerProviderStateMixin {
  late final AnimationController _liquidController;
  late final AnimationController _rippleController;
  late final AnimationController _jellyController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _liquidController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
    _jellyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
  }

  @override
  void dispose() {
    _liquidController.dispose();
    _rippleController.dispose();
    _jellyController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    HapticFeedback.lightImpact();
    setState(() => _isPressed = true);
    _rippleController.forward(from: 0);
  }

  void _handleTapUp(TapUpDetails _) {
    setState(() => _isPressed = false);
    _jellyController.forward(from: 0);
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: () {
        setState(() => _isPressed = false);
        _jellyController.forward(from: 0);
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _liquidController,
            _rippleController,
            _jellyController,
          ]),
          builder: (context, _) {
            final t = _liquidController.value;
            final angle = t * 2 * math.pi;
            final pulse = 0.5 + 0.5 * math.sin(angle);
            final bobY = math.sin(angle) * 2.1;

            // Organic surface-tension corner morphing (keeps capsule silky & fluid)
            final w1 = math.sin(angle) * 4.5;
            final w2 = math.cos(angle) * 4.5;
            final outerRadius = BorderRadius.only(
              topLeft: Radius.circular(27 + w1),
              topRight: Radius.circular(27 - w2),
              bottomRight: Radius.circular(27 + w1),
              bottomLeft: Radius.circular(27 - w2),
            );
            final innerRadius = BorderRadius.only(
              topLeft: Radius.circular(24.5 + w1),
              topRight: Radius.circular(24.5 - w2),
              bottomRight: Radius.circular(24.5 + w1),
              bottomLeft: Radius.circular(24.5 - w2),
            );

            // Elastic liquid jelly wobble after release
            final jt = _jellyController.isAnimating ? _jellyController.value : 0.0;
            final jellyWave = jt > 0
                ? math.sin(jt * 3 * math.pi) * (1.0 - jt) * 0.08
                : 0.0;

            return Transform.scale(
              scaleX: 1.0 + jellyWave,
              scaleY: 1.0 - jellyWave * 0.85,
              child: Container(
                padding: const EdgeInsets.all(2.4),
                decoration: BoxDecoration(
                  borderRadius: outerRadius,
                  gradient: SweepGradient(
                    transform: GradientRotation(angle * 0.5),
                    colors: const [
                      Color(0xFFFFFFFF),
                      Color(0xFF7DD3FC),
                      Color(0xFF3B82F6),
                      Color(0xFFFFFFFF),
                      Color(0xFFA5B4FC),
                      Color(0xFFFFFFFF),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.94),
                      blurRadius: 10,
                      offset: const Offset(-2, -3),
                    ),
                    BoxShadow(
                      color: const Color(0xFF0EA5E9).withValues(
                        alpha: _isPressed ? 0.28 : (0.34 + pulse * 0.12),
                      ),
                      blurRadius: _isPressed ? 12 : (22 + pulse * 7),
                      offset: Offset(0, _isPressed ? 4 : 10),
                    ),
                    BoxShadow(
                      color: const Color(0xFF2563EB).withValues(alpha: 0.24),
                      blurRadius: 14,
                      offset: const Offset(3, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: innerRadius,
                  child: CustomPaint(
                    painter: _LiquidWaveFabPainter(
                      progress: t,
                      rippleProgress: _rippleController.isAnimating
                          ? _rippleController.value
                          : 0.0,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(7, 7, 15, 7),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Squishing pearl liquid droplet icon bobbing on the waves
                          Transform.translate(
                            offset: Offset(0, bobY),
                            child: Transform.scale(
                              scaleX: 1.0 + math.sin(angle * 2) * 0.04,
                              scaleY: 1.0 - math.sin(angle * 2) * 0.04,
                              child: Container(
                                width: 37,
                                height: 37,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [Colors.white, Color(0xFFE0F2FE)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.96),
                                    width: 1.6,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF0369A1)
                                          .withValues(alpha: 0.30),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.person_add_alt_1_rounded,
                                  color: AppColors.primary,
                                  size: 18.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            widget.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                              letterSpacing: 0.1,
                              shadows: [
                                Shadow(
                                  color: Color(0x660F172A),
                                  blurRadius: 4,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.26),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.65),
                                width: 1.2,
                              ),
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LiquidWaveFabPainter extends CustomPainter {
  final double progress;
  final double rippleProgress;

  const _LiquidWaveFabPainter({
    required this.progress,
    required this.rippleProgress,
  });

  static const _bubbles = [
    (xFactor: 0.22, radius: 3.4, phase: 0.04),
    (xFactor: 0.36, radius: 2.3, phase: 0.31),
    (xFactor: 0.51, radius: 3.8, phase: 0.58),
    (xFactor: 0.66, radius: 2.5, phase: 0.17),
    (xFactor: 0.79, radius: 3.1, phase: 0.77),
    (xFactor: 0.90, radius: 2.2, phase: 0.44),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final angle = progress * 2 * math.pi;

    // 1. Translucent crystal-ice top pocket so rolling wave crests pop cleanly
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFE0F2FE),
            Color(0xFFBAE6FD),
            Color(0xFF38BDF8),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );

    // 2. Back high-sloshing turquoise-indigo wave
    final backWave = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 2) {
      final y = size.height * 0.16 +
          math.sin((x / size.width) * 2.6 * math.pi + angle) * 5.2 +
          math.cos((x / size.width) * 1.4 * math.pi - angle * 2) * 2.4;
      backWave.lineTo(x, y);
    }
    backWave
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(
      backWave,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF38BDF8).withValues(alpha: 0.85),
            const Color(0xFF4F46E5).withValues(alpha: 0.88),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );

    // 3. Swirling luminous viscous fluid blobs drifting inside the liquid
    final blob1X = size.width * (0.50 + 0.34 * math.sin(angle));
    final blob1Y = size.height * (0.58 + 0.14 * math.cos(angle * 2));
    canvas.drawCircle(
      Offset(blob1X, blob1Y),
      size.height * 0.56,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF22D3EE).withValues(alpha: 0.68),
            const Color(0xFF22D3EE).withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(blob1X, blob1Y),
            radius: size.height * 0.56,
          ),
        ),
    );

    final blob2X = size.width * (0.50 - 0.32 * math.cos(angle));
    final blob2Y = size.height * (0.62 - 0.12 * math.sin(angle * 2));
    canvas.drawCircle(
      Offset(blob2X, blob2Y),
      size.height * 0.52,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF818CF8).withValues(alpha: 0.65),
            const Color(0xFF818CF8).withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(blob2X, blob2Y),
            radius: size.height * 0.52,
          ),
        ),
    );

    // 4. Front rolling royal-cobalt wave + bright glowing white-cyan meniscus line
    final frontWave = Path()..moveTo(0, size.height);
    final crestLine = Path();
    for (double x = 0; x <= size.width; x += 2) {
      final y = size.height * 0.25 +
          math.sin((x / size.width) * 3.0 * math.pi - angle * 2) * 4.6 +
          math.cos((x / size.width) * 1.5 * math.pi + angle) * 2.4;
      frontWave.lineTo(x, y);
      if (x == 0) {
        crestLine.moveTo(x, y);
      } else {
        crestLine.lineTo(x, y);
      }
    }
    frontWave
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(
      frontWave,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF2563EB).withValues(alpha: 0.86),
            const Color(0xFF1D4ED8).withValues(alpha: 0.90),
            const Color(0xFF0284C7).withValues(alpha: 0.88),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );

    canvas.drawPath(
      crestLine,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // 5. Rising translucent pearl micro-bubbles (rim + soft inner shine)
    for (final b in _bubbles) {
      final t = (b.phase + progress) % 1.0;
      final y = size.height * (0.95 - t * 0.80);
      final wobbleX = math.sin(t * 2 * math.pi + b.phase * 10) * 4.0;
      final x = size.width * b.xFactor + wobbleX;
      final fade = math.sin(t * math.pi).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(x, y),
        b.radius,
        Paint()..color = Colors.white.withValues(alpha: 0.32 * fade),
      );
      canvas.drawCircle(
        Offset(x, y),
        b.radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.65 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
    }

    // 6. Double tap splash ripple waves
    if (rippleProgress > 0.0 && rippleProgress < 1.0) {
      final fade = (1.0 - rippleProgress).clamp(0.0, 1.0);
      final r1 = size.width * 0.95 * rippleProgress;
      final r2 = size.width * 0.65 * rippleProgress;
      canvas.drawCircle(
        Offset(size.width * 0.38, size.height * 0.5),
        r1,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.42 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2 * fade,
      );
      canvas.drawCircle(
        Offset(size.width * 0.38, size.height * 0.5),
        r2,
        Paint()
          ..color = const Color(0xFF7DD3FC).withValues(alpha: 0.45 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0 * fade,
      );
    }

    // 7. Curved 3D glass capsule top reflection + bottom aqua caustic rim
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.36),
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.52),
            Colors.white.withValues(alpha: 0.0),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.36)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.78, size.width, size.height * 0.22),
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF67E8F9).withValues(alpha: 0.0),
            const Color(0xFF67E8F9).withValues(alpha: 0.28),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(
          Rect.fromLTWH(0, size.height * 0.78, size.width, size.height * 0.22),
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _LiquidWaveFabPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.rippleProgress != rippleProgress;
}
