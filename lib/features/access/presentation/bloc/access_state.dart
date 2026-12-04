import 'package:equatable/equatable.dart';
import '../../data/models/device_access_model.dart';

abstract class AccessState extends Equatable {
  const AccessState();

  @override
  List<Object?> get props => [];
}

class AccessInitial extends AccessState {}

class AccessChecking extends AccessState {}

class AccessResolved extends AccessState {
  final DeviceAccessModel access;
  final bool isSubmittingRequest;
  final String? requestError;

  const AccessResolved(
    this.access, {
    this.isSubmittingRequest = false,
    this.requestError,
  });

  @override
  List<Object?> get props => [access, isSubmittingRequest, requestError];
}
