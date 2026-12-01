import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/room_model.dart';
import '../../data/repositories/room_repository.dart';
import 'room_event.dart';
import 'room_state.dart';

class RoomBloc extends Bloc<RoomEvent, RoomState> {
  final RoomRepository _roomRepository;

  RoomBloc({required RoomRepository roomRepository})
      : _roomRepository = roomRepository,
        super(RoomInitial()) {
    on<LoadRooms>(_onLoadRooms);
    on<AddRoomEvent>(_onAddRoom);
    on<UpdateRoomEvent>(_onUpdateRoom);
    on<DeleteRoomEvent>(_onDeleteRoom);
  }

  Future<void> _onLoadRooms(LoadRooms event, Emitter<RoomState> emit) async {
    emit(RoomLoading());
    await emit.forEach<List<RoomModel>>(
      _roomRepository.getRoomsStream(),
      onData: (rooms) => RoomLoaded(rooms),
      onError: (error, stackTrace) => RoomError(error.toString()),
    );
  }

  Future<void> _onAddRoom(AddRoomEvent event, Emitter<RoomState> emit) async {
    try {
      await _roomRepository.addRoom(event.room);
    } catch (e) {
      emit(RoomError(e.toString()));
    }
  }

  Future<void> _onUpdateRoom(UpdateRoomEvent event, Emitter<RoomState> emit) async {
    try {
      await _roomRepository.updateRoom(event.room);
    } catch (e) {
      emit(RoomError(e.toString()));
    }
  }

  Future<void> _onDeleteRoom(DeleteRoomEvent event, Emitter<RoomState> emit) async {
    try {
      await _roomRepository.deleteRoom(event.roomId);
    } catch (e) {
      emit(RoomError(e.toString()));
    }
  }
}
