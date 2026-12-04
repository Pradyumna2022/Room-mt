import 'package:flutter/material.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/core/utils/billing_cycle_helper.dart';
import 'package:rentmt/features/billing/data/models/payment_model.dart';
import 'package:rentmt/features/tenants/data/repositories/tenant_repository.dart';

class PaymentsHistoryScreen extends StatelessWidget {
  const PaymentsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final tenantRepository = TenantRepository();

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        title: Text(l10n.paymentsHistoryTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<PaymentModel>>(
        stream: tenantRepository.getPaymentsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(l10n.errorPrefix('${snapshot.error}')));
          }

          final payments = snapshot.data ?? [];
          if (payments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    l10n.noPaymentsRecorded,
                    style: TextStyle(fontSize: 16, color: p.textSecondary),
                  ),
                ],
              ),
            );
          }

          final totalSum = payments.fold(0.0, (sum, p) => sum + p.amount);

          return Column(
            children: [
              // Total summary banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.totalCollectionsLabel,
                          style: TextStyle(fontSize: 13, color: p.textSecondary),
                        ),
                        Text(
                          l10n.allTimeRecordedLabel,
                          style: TextStyle(fontSize: 11, color: p.textSecondary),
                        ),
                      ],
                    ),
                    Text(
                      '₹${totalSum.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Payments list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: payments.length,
                  itemBuilder: (context, index) {
                    final payment = payments[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                      color: p.surface,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.secondary.withOpacity(0.15),
                          child: const Icon(Icons.arrow_downward, color: AppColors.secondary),
                        ),
                        title: Text(
                          payment.tenantName,
                          style: TextStyle(fontWeight: FontWeight.bold, color: p.textPrimary),
                        ),
                        subtitle: Text(
                          'Room ${payment.roomNumber} • ${payment.paymentMode} • ${BillingCycleHelper.formatDate(payment.paymentDate)}',
                          style: TextStyle(fontSize: 12, color: p.textSecondary),
                        ),
                        trailing: Text(
                          '+₹${payment.amount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
