import 'package:equatable/equatable.dart';

abstract class AccessEvent extends Equatable {
  const AccessEvent();

  @override
  List<Object?> get props => [];
}

class CheckDeviceAccess extends AccessEvent {}

class SubmitActivationRequest extends AccessEvent {
  final String phone;
  final String? name;

  const SubmitActivationRequest({
    required this.phone,
    this.name,
  });

  @override
  List<Object?> get props => [phone, name];
}
