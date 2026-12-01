import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/tenant_model.dart';
import '../../data/repositories/tenant_repository.dart';
import 'tenant_event.dart';
import 'tenant_state.dart';

class TenantBloc extends Bloc<TenantEvent, TenantState> {
  final TenantRepository _tenantRepository;

  TenantBloc({required TenantRepository tenantRepository})
      : _tenantRepository = tenantRepository,
        super(TenantInitial()) {
    on<LoadTenants>(_onLoadTenants);
    on<AddTenantEvent>(_onAddTenant);
    on<UpdateTenantEvent>(_onUpdateTenant);
    on<DeleteTenantEvent>(_onDeleteTenant);
    on<RecordPaymentEvent>(_onRecordPayment);
  }

  Future<void> _onLoadTenants(LoadTenants event, Emitter<TenantState> emit) async {
    emit(TenantLoading());
    await emit.forEach<List<TenantModel>>(
      _tenantRepository.getTenantsStream(),
      onData: (tenants) => TenantLoaded(tenants),
      onError: (error, stackTrace) => TenantError(error.toString()),
    );
  }

  Future<void> _onAddTenant(AddTenantEvent event, Emitter<TenantState> emit) async {
    try {
      await _tenantRepository.addTenant(event.tenant);
    } catch (e) {
      emit(TenantError(e.toString()));
    }
  }

  Future<void> _onUpdateTenant(UpdateTenantEvent event, Emitter<TenantState> emit) async {
    try {
      await _tenantRepository.updateTenant(event.tenant);
    } catch (e) {
      emit(TenantError(e.toString()));
    }
  }

  Future<void> _onDeleteTenant(DeleteTenantEvent event, Emitter<TenantState> emit) async {
    try {
      await _tenantRepository.deleteTenant(event.tenantId, event.roomId);
    } catch (e) {
      emit(TenantError(e.toString()));
    }
  }

  Future<void> _onRecordPayment(RecordPaymentEvent event, Emitter<TenantState> emit) async {
    try {
      await _tenantRepository.recordPayment(
        payment: event.payment,
        tenant: event.tenant,
        advanceCycle: event.advanceCycle,
      );
    } catch (e) {
      emit(TenantError(e.toString()));
    }
  }
}
