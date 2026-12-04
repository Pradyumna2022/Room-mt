import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/device_access_model.dart';
import '../../data/repositories/device_access_repository.dart';
import 'access_event.dart';
import 'access_state.dart';

class _AccessUpdated extends AccessEvent {
  final DeviceAccessModel access;
  const _AccessUpdated(this.access);

  @override
  List<Object?> get props => [access];
}

class AccessBloc extends Bloc<AccessEvent, AccessState> {
  final DeviceAccessRepository _repository;
  StreamSubscription<DeviceAccessModel>? _accessSub;

  AccessBloc({required DeviceAccessRepository repository})
      : _repository = repository,
        super(AccessInitial()) {
    on<CheckDeviceAccess>(_onCheckDeviceAccess);
    on<SubmitActivationRequest>(_onSubmitActivationRequest);
    on<_AccessUpdated>((event, emit) => emit(AccessResolved(event.access)));
  }

  Future<void> _onCheckDeviceAccess(
    CheckDeviceAccess event,
    Emitter<AccessState> emit,
  ) async {
    await _accessSub?.cancel();
    if (state is AccessInitial) {
      emit(AccessChecking());
    }
    _accessSub = _repository.watchDeviceAccess().listen(
      (access) => add(_AccessUpdated(access)),
      onError: (_) {
        if (state is! AccessResolved) {
          add(_AccessUpdated(DeviceAccessModel(
            deviceId: 'local_device',
            deviceModel: '',
            trialEndsAt: DateTime.now().add(const Duration(days: 7)),
          )));
        }
      },
    );
  }

  Future<void> _onSubmitActivationRequest(
    SubmitActivationRequest event,
    Emitter<AccessState> emit,
  ) async {
    final current = state;
    if (current is! AccessResolved) return;

    emit(AccessResolved(current.access, isSubmittingRequest: true));
    try {
      await _repository.submitActivationRequest(
        phone: event.phone,
        name: event.name,
      );
      emit(AccessResolved(
        current.access.copyWith(
          activationRequested: true,
          requestPhone: event.phone.trim(),
          requestName: event.name?.trim() ?? '',
        ),
        isSubmittingRequest: false,
      ));
    } catch (e) {
      emit(AccessResolved(
        current.access,
        isSubmittingRequest: false,
        requestError: e.toString(),
      ));
    }
  }

  @override
  Future<void> close() async {
    await _accessSub?.cancel();
    return super.close();
  }
}
