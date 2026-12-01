import 'package:equatable/equatable.dart';
import 'package:rentmt/core/utils/billing_cycle_helper.dart';
import 'package:rentmt/features/tenants/data/models/tenant_model.dart';

abstract class TenantState extends Equatable {
  const TenantState();

  @override
  List<Object?> get props => [];
}

class TenantInitial extends TenantState {}

class TenantLoading extends TenantState {}

class TenantLoaded extends TenantState {
  final List<TenantModel> tenants;

  const TenantLoaded(this.tenants);

  int get totalTenants => tenants.length;

  double get totalCollected => tenants.fold(0.0, (sum, t) => sum + t.paidAmount);

  double get totalDue => tenants.fold(0.0, (sum, t) {
        final effectiveDue = t.monthlyRent > 0
            ? (t.monthlyRent - t.paidAmount).clamp(0.0, 999999.0)
            : t.dueAmount;
        return sum + effectiveDue;
      });

  int get unpaidTenantsCount => tenants.where((t) {
        final effectiveDue = t.monthlyRent > 0
            ? (t.monthlyRent - t.paidAmount).clamp(0.0, 999999.0)
            : t.dueAmount;
        return effectiveDue > 0 || t.paidAmount <= 0;
      }).length;

  List<TenantModel> get overdueTenants => tenants.where((t) {
        return BillingCycleHelper.getCycleExpiryStatus(t.nextDueDate) ==
            CycleExpiryStatus.expired;
      }).toList();

  List<TenantModel> get dueSoonTenants => tenants.where((t) {
        return BillingCycleHelper.getCycleExpiryStatus(t.nextDueDate) ==
            CycleExpiryStatus.endingSoon;
      }).toList();

  List<TenantModel> getTenantsByRoom(String roomId) {
    return tenants.where((t) => t.roomId == roomId).toList();
  }

  @override
  List<Object?> get props => [tenants];
}

class TenantError extends TenantState {
  final String message;
  const TenantError(this.message);

  @override
  List<Object?> get props => [message];
}
