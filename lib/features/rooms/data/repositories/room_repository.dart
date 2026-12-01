import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room_model.dart';

class RoomRepository {
  final FirebaseFirestore _firestore;

  RoomRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _roomsCollection =>
      _firestore.collection('rooms');

  Stream<List<RoomModel>> getRoomsStream() {
    return _roomsCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => RoomModel.fromMap(doc.data(), doc.id))
          .toList()
        ..sort((a, b) => a.roomNumber.compareTo(b.roomNumber));
    });
  }

  Future<void> addRoom(RoomModel room) async {
    final docRef = _roomsCollection.doc();
    final newRoom = room.copyWith(id: docRef.id);
    await docRef.set(newRoom.toMap());
  }

  Future<void> updateRoom(RoomModel room) async {
    await _roomsCollection.doc(room.id).update(room.toMap());
  }

  Future<void> deleteRoom(String roomId) async {
    await _roomsCollection.doc(roomId).delete();
  }

  Future<void> updateOccupancy(String roomId, int delta) async {
    final docRef = _roomsCollection.doc(roomId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (snapshot.exists) {
        final current = (snapshot.data()?['currentOccupantsCount'] ?? 0) as int;
        final newCount = (current + delta).clamp(0, 999);
        transaction.update(docRef, {'currentOccupantsCount': newCount});
      }
    });
  }
}
