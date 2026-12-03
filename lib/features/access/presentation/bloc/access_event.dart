import 'package:equatable/equatable.dart';

abstract class AccessEvent extends Equatable {
  const AccessEvent();

  @override
  List<Object?> get props => [];
}

class CheckDeviceAccess extends AccessEvent {}
