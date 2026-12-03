import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rentmt/core/services/user_firestore_service.dart';
import '../models/room_model.dart';

class RoomRepository {
  final UserFirestoreService _userFirestore;

  RoomRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    UserFirestoreService? userFirestore,
  }) : _userFirestore = userFirestore ??
            UserFirestoreService(firestore: firestore, auth: auth);

  CollectionReference<Map<String, dynamic>> get _roomsCollection =>
      _userFirestore.currentUserCollection('rooms');

  Stream<List<RoomModel>> getRoomsStream() {
    return _userFirestore.watchUserCollection('rooms', (col) {
      return col.snapshots().map((snapshot) {
        return snapshot.docs
            .map((doc) => RoomModel.fromMap(doc.data(), doc.id))
            .toList()
          ..sort((a, b) => a.roomNumber.compareTo(b.roomNumber));
      });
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
    await _userFirestore.firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (snapshot.exists) {
        final current = (snapshot.data()?['currentOccupantsCount'] ?? 0) as int;
        final newCount = (current + delta).clamp(0, 999);
        transaction.update(docRef, {'currentOccupantsCount': newCount});
      }
    });
  }
}
