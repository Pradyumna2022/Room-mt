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

  const AccessResolved(this.access);

  @override
  List<Object?> get props => [access];
}
