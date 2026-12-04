import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/core/utils/billing_cycle_helper.dart';
import 'package:rentmt/features/billing/presentation/widgets/collect_rent_dialog.dart';
import 'package:rentmt/features/tenants/data/models/tenant_model.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_bloc.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_event.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_state.dart';
import 'package:rentmt/features/tenants/presentation/screens/add_edit_tenant_screen.dart';
import 'package:rentmt/features/tenants/presentation/widgets/delete_tenant_dialog.dart';

class TenantsScreen extends StatefulWidget {
  const TenantsScreen({super.key});

  @override
  State<TenantsScreen> createState() => _TenantsScreenState();
}

class _TenantsScreenState extends State<TenantsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        title: Text(l10n.tenantTrackerTitle, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.appBarGradient,
          ),
        ),
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: Text(l10n.newTenantFab),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditTenantScreen()),
          );
        },
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.searchTenantsScreenHint,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: p.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: p.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: p.border),
                ),
              ),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.toLowerCase().trim();
                });
              },
            ),
          ),

          // Tenants List
          Expanded(
            child: BlocBuilder<TenantBloc, TenantState>(
              builder: (context, state) {
                if (state is TenantLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is TenantLoaded) {
                  final filtered = state.tenants.where((t) {
                    return t.name.toLowerCase().contains(_searchQuery) ||
                        t.roomNumber.toLowerCase().contains(_searchQuery) ||
                        t.phone.contains(_searchQuery);
                  }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_off_outlined, size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            _searchQuery.isEmpty
                                ? l10n.noTenantsAdded
                                : l10n.noMatchingTenants,
                            style: TextStyle(fontSize: 16, color: p.textSecondary),
                          ),
                          if (_searchQuery.isEmpty) ...[
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const AddEditTenantScreen()),
                                );
                              },
                              icon: const Icon(Icons.person_add),
                              label: Text(l10n.addFirstTenant),
                            ),
                          ],
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final tenant = filtered[index];
                      return _buildTenantCard(context, tenant);
                    },
                  );
                }
                if (state is TenantError) {
                  return Center(child: Text(l10n.errorPrefix(state.message)));
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTenantCard(BuildContext context, TenantModel tenant) {
    final l10n = context.l10n;
    final p = context.palette;
    final status = BillingCycleHelper.getBillingStatus(
      dueDate: tenant.nextDueDate,
      pendingAmount: tenant.dueAmount,
    );
    final daysRemaining = BillingCycleHelper.getDaysRemaining(tenant.nextDueDate);

    Color statusColor;
    String statusLabel;
    switch (status) {
      case BillingStatus.paid:
        statusColor = AppColors.secondary;
        statusLabel = l10n.fullPaidBadge;
        break;
      case BillingStatus.dueSoon:
        statusColor = AppColors.warning;
        statusLabel = l10n.dueInDaysShort(daysRemaining);
        break;
      case BillingStatus.overdue:
        statusColor = AppColors.danger;
        statusLabel = l10n.daysOverdueShort(daysRemaining.abs());
        break;
      case BillingStatus.active:
        statusColor = AppColors.primaryLight;
        statusLabel = l10n.daysRemainingLabel(daysRemaining);
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: status == BillingStatus.overdue
              ? AppColors.danger.withOpacity(0.5)
              : p.border,
          width: status == BillingStatus.overdue ? 1.5 : 1.0,
        ),
      ),
      color: p.surface,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.12),
                        child: Text(
                          tenant.name.isNotEmpty ? tenant.name[0].toUpperCase() : '?',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tenant.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: p.textPrimary,
                              ),
                            ),
                            Text(
                              tenant.roomNumber.isNotEmpty
                                  ? 'Room ${tenant.roomNumber} • Ph: ${tenant.phone}'
                                  : 'Ph: +91 ${tenant.phone}',
                              style: TextStyle(
                                fontSize: 12,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            // Financial & 30-Day Cycle Info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoColumn(
                  l10n.roomArrivedDateCol,
                  BillingCycleHelper.formatDate(tenant.checkInDate),
                ),
                _buildInfoColumn(
                  l10n.nextDueDateCol,
                  BillingCycleHelper.formatDate(tenant.nextDueDate),
                  isAlert: status == BillingStatus.overdue,
                ),
                _buildInfoColumn(
                  l10n.paidChipLabel,
                  '₹${tenant.paidAmount.toStringAsFixed(0)}',
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: tenant.dueAmount > 0
                  ? MainAxisAlignment.spaceBetween
                  : MainAxisAlignment.end,
              children: [
                // Quick Collect Button (only when rent is pending)
                if (tenant.dueAmount > 0)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.payment, size: 16),
                    label: Text(l10n.collectRentBtn, style: const TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => CollectRentDialog(tenant: tenant),
                      );
                    },
                  ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      tooltip: l10n.editTenantTooltip,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddEditTenantScreen(tenant: tenant),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout, size: 20, color: AppColors.danger),
                      tooltip: l10n.removeTenantTooltip,
                      onPressed: () => _confirmCheckoutTenant(context, tenant),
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

  Widget _buildInfoColumn(String label, String value, {bool isAlert = false}) {
    final p = context.palette;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5, color: p.textSecondary),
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
                color: isAlert ? p.dangerOnSoft : p.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmCheckoutTenant(BuildContext context, TenantModel tenant) {
    DeleteTenantDialog.show(
      context: context,
      tenant: tenant,
      effectiveDue: tenant.dueAmount,
      isCheckout: true,
      onConfirmDelete: () {
        context.read<TenantBloc>().add(
              DeleteTenantEvent(tenantId: tenant.id, roomId: tenant.roomId),
            );
      },
    );
  }
}
