import 'package:equatable/equatable.dart';
import '../../data/models/room_model.dart';

abstract class RoomState extends Equatable {
  const RoomState();

  @override
  List<Object?> get props => [];
}

class RoomInitial extends RoomState {}

class RoomLoading extends RoomState {}

class RoomLoaded extends RoomState {
  final List<RoomModel> rooms;

  const RoomLoaded(this.rooms);

  int get totalRooms => rooms.length;
  int get totalCapacity => rooms.fold(0, (sum, r) => sum + r.capacity);
  int get totalOccupied => rooms.fold(0, (sum, r) => sum + r.currentOccupantsCount);
  int get totalVacant => (totalCapacity - totalOccupied).clamp(0, totalCapacity);

  @override
  List<Object?> get props => [rooms];
}

class RoomError extends RoomState {
  final String message;
  const RoomError(this.message);

  @override
  List<Object?> get props => [message];
}
