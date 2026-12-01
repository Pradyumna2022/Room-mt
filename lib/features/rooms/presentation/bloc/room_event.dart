import 'package:equatable/equatable.dart';
import '../../data/models/room_model.dart';

abstract class RoomEvent extends Equatable {
  const RoomEvent();

  @override
  List<Object?> get props => [];
}

class LoadRooms extends RoomEvent {}

class RoomsUpdated extends RoomEvent {
  final List<RoomModel> rooms;
  const RoomsUpdated(this.rooms);

  @override
  List<Object?> get props => [rooms];
}

class AddRoomEvent extends RoomEvent {
  final RoomModel room;
  const AddRoomEvent(this.room);

  @override
  List<Object?> get props => [room];
}

class UpdateRoomEvent extends RoomEvent {
  final RoomModel room;
  const UpdateRoomEvent(this.room);

  @override
  List<Object?> get props => [room];
}

class DeleteRoomEvent extends RoomEvent {
  final String roomId;
  const DeleteRoomEvent(this.roomId);

  @override
  List<Object?> get props => [roomId];
}
