import 'package:equatable/equatable.dart';
import 'package:rentmt/features/billing/data/models/payment_model.dart';
import 'package:rentmt/features/tenants/data/models/tenant_model.dart';

abstract class TenantEvent extends Equatable {
  const TenantEvent();

  @override
  List<Object?> get props => [];
}

class LoadTenants extends TenantEvent {}

class TenantsUpdated extends TenantEvent {
  final List<TenantModel> tenants;
  const TenantsUpdated(this.tenants);

  @override
  List<Object?> get props => [tenants];
}

class AddTenantEvent extends TenantEvent {
  final TenantModel tenant;
  const AddTenantEvent(this.tenant);

  @override
  List<Object?> get props => [tenant];
}

class UpdateTenantEvent extends TenantEvent {
  final TenantModel tenant;
  const UpdateTenantEvent(this.tenant);

  @override
  List<Object?> get props => [tenant];
}

class DeleteTenantEvent extends TenantEvent {
  final String tenantId;
  final String roomId;
  const DeleteTenantEvent({required this.tenantId, required this.roomId});

  @override
  List<Object?> get props => [tenantId, roomId];
}

class RecordPaymentEvent extends TenantEvent {
  final PaymentModel payment;
  final TenantModel tenant;
  final bool advanceCycle;

  const RecordPaymentEvent({
    required this.payment,
    required this.tenant,
    this.advanceCycle = false,
  });

  @override
  List<Object?> get props => [payment, tenant, advanceCycle];
}
