import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/services/connectivity_service.dart';
import 'package:rentmt/core/utils/billing_cycle_helper.dart';
import 'package:rentmt/features/access/data/models/device_access_model.dart';
import 'package:rentmt/features/access/presentation/bloc/access_bloc.dart';
import 'package:rentmt/features/access/presentation/bloc/access_state.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_event.dart';
import 'package:rentmt/features/auth/presentation/screens/login_screen.dart';
import 'package:rentmt/features/billing/presentation/widgets/collect_rent_dialog.dart';
import 'package:rentmt/features/tenants/data/models/tenant_model.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_bloc.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_event.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_state.dart';
import 'package:rentmt/features/tenants/presentation/screens/add_edit_tenant_screen.dart';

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
    if (t.monthlyRent > 0) {
      return (t.monthlyRent - t.paidAmount).clamp(0.0, 999999.0);
    }
    return t.dueAmount;
  }

  bool _isFullPaid(TenantModel t) {
    return _getEffectiveDue(t) <= 0 && t.paidAmount > 0;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final ownerName = (user?.displayName != null && user!.displayName!.isNotEmpty)
        ? user.displayName!
        : 'Pradyumn';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 16,
        leadingWidth: 54,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.15),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.appBarGradient,
          ),
        ),
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
              ),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                backgroundImage:
                    user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                child: user?.photoURL == null
                    ? Text(
                        ownerName.isNotEmpty ? ownerName[0].toUpperCase() : 'P',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Hi, $ownerName 👋',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16.5,
                color: Colors.white,
                letterSpacing: 0.1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Text(
              'Lodge & Kirayedar Manager',
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.white70,
                fontWeight: FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded, size: 21, color: Colors.white),
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
        label: const Text(
          'Naya Kirayedar',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditTenantScreen()),
          );
        },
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

            // Kirayedar Section Header
            BlocBuilder<TenantBloc, TenantState>(
              builder: (context, state) {
                final count = state is TenantLoaded ? state.totalTenants : 0;
                return Row(
                  children: [
                    const Text(
                      'Kirayedar List',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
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
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              const Icon(Icons.timer_outlined, color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Demo Trial Active: $daysLeft ${daysLeft == 1 ? "din" : "din"} baki hain',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              Text(
                access.deviceId.length > 8
                    ? 'ID: ${access.deviceId.substring(0, 8)}'
                    : 'ID: ${access.deviceId}',
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOfflineBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: const Row(
        children: [
          Icon(Icons.cloud_off_rounded, color: AppColors.warningText, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Offline Mode: Data local storage me save ho raha hai. Internet aate hi automatic sync ho jayega.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.warningText,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Naam, phone ya room number se search karein...',
          hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          prefixIcon: const Icon(Icons.search_rounded, size: 21, color: AppColors.primary),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.cancel_rounded, size: 19, color: AppColors.textSecondary),
                  tooltip: 'Clear search',
                  onPressed: _clearSearch,
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
        final tenants = state is TenantLoaded ? state.tenants : <TenantModel>[];
        final allCount = tenants.length;
        final fullPaidCount = tenants.where(_isFullPaid).length;
        final pendingCount = tenants.where((t) => !_isFullPaid(t)).length;
        final dueSoonCount = tenants.where((t) {
          final expiry = BillingCycleHelper.getCycleExpiryStatus(t.nextDueDate);
          return expiry == CycleExpiryStatus.endingSoon ||
              expiry == CycleExpiryStatus.expired;
        }).length;

        final filters = [
          {
            'key': 'All',
            'label': 'Sabhi ($allCount)',
            'icon': Icons.people_alt_rounded,
          },
          {
            'key': 'Paid This Month',
            'label': 'Pura Jama ($fullPaidCount)',
            'icon': Icons.check_circle_rounded,
          },
          {
            'key': 'Pending',
            'label': 'Rent Baki ($pendingCount)',
            'icon': Icons.pending_actions_rounded,
          },
          {
            'key': 'Due 30d',
            'label': 'Khatam Hone Wala ($dueSoonCount)',
            'icon': Icons.alarm_rounded,
          },
        ];

        Widget buildFilterPill(Map<String, Object> f) {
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
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 1.5 : 1.1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.25),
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
                      color: isSelected ? Colors.white : AppColors.textSecondary,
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
                          color: isSelected ? Colors.white : AppColors.textPrimary,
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
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, tenantState) {
        int totalKirayedar = 0;
        double totalCollected = 0.0;
        double totalDue = 0.0;
        int unpaidCount = 0;

        if (tenantState is TenantLoaded) {
          totalKirayedar = tenantState.totalTenants;
          totalCollected = tenantState.totalCollected;
          totalDue = tenantState.totalDue;
          unpaidCount = tenantState.unpaidTenantsCount;
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: 'Total Kirayedar',
                    value: '$totalKirayedar Log',
                    subtitle: 'Sabhi rooms me',
                    icon: Icons.people_outline_rounded,
                    iconBg: AppColors.primaryLight,
                    iconColor: AppColors.primary,
                    isHighlighted: _selectedFilter == 'All',
                    onTap: () => setState(() {
                      _selectedFilter = 'All';
                      _currentPage = 1;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricCard(
                    title: 'Abhi Tak Jama',
                    value: '₹${totalCollected.toStringAsFixed(0)}',
                    subtitle: 'Kul paise mile',
                    icon: Icons.account_balance_wallet_outlined,
                    iconBg: AppColors.successBg,
                    iconColor: AppColors.successText,
                    valueColor: AppColors.successText,
                    isHighlighted: _selectedFilter == 'Paid This Month',
                    onTap: () => setState(() {
                      _selectedFilter = 'Paid This Month';
                      _currentPage = 1;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: 'Kul Baki Rent',
                    value: '₹${totalDue.toStringAsFixed(0)}',
                    subtitle: 'Vasoolna baki hai',
                    icon: Icons.currency_rupee_rounded,
                    iconBg: AppColors.dangerBg,
                    iconColor: AppColors.dangerText,
                    valueColor: totalDue > 0 ? AppColors.dangerText : AppColors.textPrimary,
                    isHighlighted: _selectedFilter == 'Pending',
                    onTap: () => setState(() {
                      _selectedFilter = 'Pending';
                      _currentPage = 1;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricCard(
                    title: 'Full Rent Baki',
                    value: '$unpaidCount Kirayedar',
                    subtitle: 'Pura rent nahi diya',
                    icon: Icons.pending_actions_rounded,
                    iconBg: AppColors.warningBg,
                    iconColor: AppColors.warningText,
                    valueColor: unpaidCount > 0 ? AppColors.warningText : AppColors.textPrimary,
                    isHighlighted: false,
                    onTap: () => setState(() {
                      _selectedFilter = 'Pending';
                      _currentPage = 1;
                    }),
                  ),
                ),
              ],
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
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHighlighted ? iconColor.withValues(alpha: 0.55) : AppColors.border,
            width: isHighlighted ? 1.5 : 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: valueColor ?? AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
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

        final overdue = state.overdueTenants;
        final dueSoon = state.dueSoonTenants;
        final totalAlerts = overdue.length + dueSoon.length;

        if (totalAlerts == 0) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.warningBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.alarm_rounded, color: AppColors.warningText, size: 19),
                      const SizedBox(width: 8),
                      Text(
                        'Rent Khatam Hone Wale Alerts ($totalAlerts)',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppColors.warningText,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => setState(() {
                      _selectedFilter = 'Due 30d';
                      _currentPage = 1;
                    }),
                    child: const Text(
                      'Sab Dekhein',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...overdue.take(3).map((t) => _buildAlertTile(t, isOverdue: true)),
              ...dueSoon.take(3).map((t) => _buildAlertTile(t, isOverdue: false)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlertTile(TenantModel kirayedar, {required bool isOverdue}) {
    final days = BillingCycleHelper.getDaysRemaining(kirayedar.nextDueDate);
    final due = _getEffectiveDue(kirayedar);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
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
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  isOverdue
                      ? '${days.abs()} din pehle khatam • ${due > 0 ? "₹${due.toStringAsFixed(0)} baki" : "Cycle renew karein"}'
                      : '$days din me khatam (${BillingCycleHelper.formatDate(kirayedar.nextDueDate)})${due > 0 ? " • ₹${due.toStringAsFixed(0)} baki" : ""}',
                  style: TextStyle(
                    fontSize: 11,
                    color: isOverdue ? AppColors.dangerText : AppColors.warningText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isOverdue ? AppColors.dangerBg : Colors.white.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isOverdue
                    ? AppColors.danger.withValues(alpha: 0.3)
                    : AppColors.warning.withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              isOverdue ? 'Overdue' : (days == 0 ? 'Aaj Khatam' : '$days d baki'),
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: isOverdue ? AppColors.dangerText : AppColors.warningText,
              ),
            ),
          ),
        ],
      ),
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
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.dangerBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.danger.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: AppColors.danger, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Error: ${state.message}',
                    style: const TextStyle(fontSize: 12, color: AppColors.dangerText),
                  ),
                ),
                TextButton(
                  onPressed: () => context.read<TenantBloc>().add(LoadTenants()),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        if (state is TenantLoaded) {
          // 1. Search Query (Name, Phone, Room)
          List<TenantModel> filtered = state.tenants.where((t) {
            return t.name.toLowerCase().contains(_searchQuery) ||
                t.phone.contains(_searchQuery) ||
                t.roomNumber.toLowerCase().contains(_searchQuery);
          }).toList();

          // 2. Focused Filter Tabs
          if (_selectedFilter == 'Paid This Month') {
            filtered = filtered.where(_isFullPaid).toList();
          } else if (_selectedFilter == 'Pending') {
            filtered = filtered.where((t) => !_isFullPaid(t)).toList();
          } else if (_selectedFilter == 'Due 30d') {
            filtered = filtered.where((t) {
              final expiry = BillingCycleHelper.getCycleExpiryStatus(t.nextDueDate);
              return expiry == CycleExpiryStatus.endingSoon ||
                  expiry == CycleExpiryStatus.expired;
            }).toList();
          }

          if (filtered.isEmpty) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Icon(Icons.person_search_outlined, size: 42, color: AppColors.textMuted),
                  const SizedBox(height: 10),
                  Text(
                    _searchQuery.isEmpty && _selectedFilter == 'All'
                        ? 'Abhi koi kirayedar add nahi hua hai'
                        : 'Koi matching kirayedar nahi mila',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _searchQuery.isEmpty && _selectedFilter == 'All'
                        ? 'Naya kirayedar add karne ke liye neeche button dabayein'
                        : 'Search keyword ya filter change karke dekhein',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  if (_searchQuery.isEmpty && _selectedFilter == 'All') ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AddEditTenantScreen()),
                        );
                      },
                      icon: const Icon(Icons.person_add, size: 16),
                      label: const Text('Pehla Kirayedar Add Karein'),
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
    final startNum = (_currentPage - 1) * _pageSize + 1;
    final endNum = (_currentPage * _pageSize).clamp(1, totalItems);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Dikha raha: $startNum-$endNum / $totalItems',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                iconSize: 22,
                color: AppColors.textPrimary,
                tooltip: 'Previous Page',
                onPressed: _currentPage > 1
                    ? () => setState(() => _currentPage--)
                    : null,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$_currentPage / $totalPages',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                iconSize: 22,
                color: AppColors.textPrimary,
                tooltip: 'Next Page',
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
    switch (expiryStatus) {
      case CycleExpiryStatus.expired:
        cycleBg = AppColors.dangerBg;
        cycleTextColor = AppColors.dangerText;
        cycleLabel = '${daysRemaining.abs()}d Overdue';
        break;
      case CycleExpiryStatus.endingSoon:
        cycleBg = AppColors.warningBg;
        cycleTextColor = AppColors.warningText;
        cycleLabel = daysRemaining == 0 ? 'Aaj Khatam' : '$daysRemaining din baki';
        break;
      case CycleExpiryStatus.active:
        cycleBg = AppColors.primaryLight;
        cycleTextColor = AppColors.primary;
        cycleLabel = '$daysRemaining din baki';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: expiryStatus == CycleExpiryStatus.expired
              ? AppColors.danger.withValues(alpha: 0.45)
              : AppColors.border,
          width: expiryStatus == CycleExpiryStatus.expired ? 1.4 : 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Row: Avatar + Name + Tappable Room Tag + 30-Day Cycle Status Pill
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: isFullPaid
                          ? [const Color(0xFF10B981), const Color(0xFF047857)]
                          : [const Color(0xFF2563EB), const Color(0xFF1D4ED8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    kirayedar.name.isNotEmpty ? kirayedar.name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 16.5,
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
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (kirayedar.roomNumber.isNotEmpty) ...[
                            const SizedBox(width: 7),
                            InkWell(
                              borderRadius: BorderRadius.circular(6),
                              onTap: () => _applyRoomSearch(kirayedar.roomNumber),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                decoration: BoxDecoration(
                                  color: AppColors.roomTagBg,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.roomTagBorder),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.meeting_room_rounded,
                                      size: 11,
                                      color: AppColors.roomTagText,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      kirayedar.roomNumber,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.roomTagText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        kirayedar.phone.isNotEmpty
                            ? 'Ph: ${kirayedar.phone}'
                            : 'Mobile number nahi diya',
                        style: TextStyle(
                          fontSize: 12,
                          color: kirayedar.phone.isNotEmpty
                              ? AppColors.textSecondary
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: cycleBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    cycleLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: cycleTextColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 2. Payment Progress Highlight Banner ("2300 me se abhi 500 hi jama hai")
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: isFullPaid ? AppColors.successBg : const Color(0xFFFFF8F6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isFullPaid
                      ? AppColors.success.withValues(alpha: 0.3)
                      : AppColors.warning.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          fullRent > 0
                              ? (due <= 0
                                  ? '₹${fullRent.toStringAsFixed(0)} Pura Jama Hai ✓'
                                  : '₹${fullRent.toStringAsFixed(0)} me se ₹${paid.toStringAsFixed(0)} jama hai')
                              : 'Abhi Tak Jama: ₹${paid.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isFullPaid ? AppColors.successText : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isFullPaid
                              ? AppColors.success.withValues(alpha: 0.18)
                              : AppColors.dangerBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isFullPaid
                              ? 'Full Paid'
                              : '₹${due.toStringAsFixed(0)} Baki',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isFullPaid ? AppColors.successText : AppColors.dangerText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (fullRent > 0) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: Colors.black.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isFullPaid
                              ? AppColors.success
                              : (paid > 0 ? AppColors.primary : AppColors.danger),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 3. Dates Row: Check-in, 30-Day Rent Khatam Date, Last Paid Date
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoColumn(
                    'Check-in',
                    BillingCycleHelper.formatDate(kirayedar.checkInDate),
                  ),
                  _buildInfoColumn(
                    'Agla Rent Date',
                    BillingCycleHelper.formatDate(kirayedar.nextDueDate),
                    isAlert: expiryStatus == CycleExpiryStatus.expired ||
                        expiryStatus == CycleExpiryStatus.endingSoon,
                  ),
                  _buildInfoColumn(
                    'Last Paid',
                    kirayedar.lastPaidDate != null
                        ? BillingCycleHelper.formatDate(kirayedar.lastPaidDate!)
                        : 'Abhi Nahi',
                    isSecondary: kirayedar.lastPaidDate != null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 4. Bottom Actions: [+ Paise Jodein], [Edit], [Delete]
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    elevation: 1,
                    shadowColor: AppColors.success.withValues(alpha: 0.3),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                  label: Text(
                    due > 0 ? '+ Paise Jodein' : '+ Naya Mahina',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => CollectRentDialog(tenant: kirayedar),
                    );
                  },
                ),

                Row(
                  children: [
                    // Edit button
                    Container(
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 17, color: AppColors.textPrimary),
                        tooltip: 'Kirayedar Edit Karein',
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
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

                    // Delete button
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.dangerBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded,
                            size: 17, color: AppColors.dangerText),
                        tooltip: 'Kirayedar Delete Karein',
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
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
    );
  }

  Widget _buildInfoColumn(
    String label,
    String value, {
    bool isAlert = false,
    bool isSecondary = false,
  }) {
    Color valueColor = AppColors.textPrimary;
    if (isAlert) valueColor = AppColors.dangerText;
    if (isSecondary) valueColor = AppColors.successText;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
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
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Delete Kirayedar',
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, anim1, anim2) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 22),
            SizedBox(width: 8),
            Text('Kirayedar Delete Karein?',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.5)),
          ],
        ),
        content: Text(
          'Kya aap "${kirayedar.name}" ko list se permanently hatana chahte hain?\n\nJama: ₹${kirayedar.paidAmount.toStringAsFixed(0)} | Baki: ₹${due.toStringAsFixed(0)}',
          style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              context.read<TenantBloc>().add(
                    DeleteTenantEvent(tenantId: kirayedar.id, roomId: kirayedar.roomId),
                  );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${kirayedar.name} delete ho gaye'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  backgroundColor: AppColors.danger,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      transitionBuilder: (ctx, anim1, anim2, child) {
        return Transform.scale(
          scale: Curves.easeOutBack.transform(anim1.value),
          child: Opacity(opacity: anim1.value, child: child),
        );
      },
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text(
          'Kya aap apne account se logout karna chahte hain?',
          style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthBloc>().add(SignOutRequested());
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
