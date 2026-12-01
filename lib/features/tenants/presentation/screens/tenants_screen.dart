import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/utils/billing_cycle_helper.dart';
import 'package:rentmt/features/billing/presentation/widgets/collect_rent_dialog.dart';
import 'package:rentmt/features/tenants/data/models/tenant_model.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_bloc.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_event.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_state.dart';
import 'package:rentmt/features/tenants/presentation/screens/add_edit_tenant_screen.dart';

class TenantsScreen extends StatefulWidget {
  const TenantsScreen({super.key});

  @override
  State<TenantsScreen> createState() => _TenantsScreenState();
}

class _TenantsScreenState extends State<TenantsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kirayedar & Rent Tracker', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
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
        label: const Text('Naya Kirayedar'),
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
                hintText: 'Kirayedar ka naam, room ya phone se khojein...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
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
                                ? 'Abhi koi kirayedar add nahi hua hai'
                                : 'Koi matching kirayedar nahi mila',
                            style: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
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
                              label: const Text('Pehla Kirayedar Add Karein'),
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
                  return Center(child: Text('Error: ${state.message}'));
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
        statusLabel = 'Paid';
        break;
      case BillingStatus.dueSoon:
        statusColor = AppColors.warning;
        statusLabel = 'Due in $daysRemaining d';
        break;
      case BillingStatus.overdue:
        statusColor = AppColors.danger;
        statusLabel = 'Overdue by ${daysRemaining.abs()} d';
        break;
      case BillingStatus.active:
        statusColor = AppColors.primaryLight;
        statusLabel = '$daysRemaining days left';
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
              : AppColors.border,
          width: status == BillingStatus.overdue ? 1.5 : 1.0,
        ),
      ),
      color: AppColors.surface,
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
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              tenant.roomNumber.isNotEmpty
                                  ? 'Room ${tenant.roomNumber} • Ph: ${tenant.phone}'
                                  : 'Ph: +91 ${tenant.phone}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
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
                  'Check-in Date',
                  BillingCycleHelper.formatDate(tenant.checkInDate),
                ),
                _buildInfoColumn(
                  'Next Due Date',
                  BillingCycleHelper.formatDate(tenant.nextDueDate),
                  isAlert: status == BillingStatus.overdue,
                ),
                _buildInfoColumn(
                  'Paid Amount',
                  '₹${tenant.paidAmount.toStringAsFixed(0)}',
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Quick Collect Button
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
                  label: const Text('Collect Rent', style: TextStyle(fontWeight: FontWeight.bold)),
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
                      tooltip: 'Kirayedar Edit Karein',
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
                      tooltip: 'Kirayedar Remove Karein',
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
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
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
                color: isAlert ? AppColors.danger : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmCheckoutTenant(BuildContext context, TenantModel tenant) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${tenant.name} ko hatayein?'),
        content: Text(
          'Room ${tenant.roomNumber} me ek bed khali ho jayega aur kirayedar ka record delete ho jayega.\n\nBaki Rent: ₹${tenant.dueAmount.toStringAsFixed(0)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              context.read<TenantBloc>().add(
                    DeleteTenantEvent(tenantId: tenant.id, roomId: tenant.roomId),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Checkout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
