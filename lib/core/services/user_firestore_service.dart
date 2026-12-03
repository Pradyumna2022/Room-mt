import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Provides user-isolated Firestore subcollections (`users/{uid}/...`) and
/// switches snapshot streams automatically when the signed-in account changes.
class UserFirestoreService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  UserFirestoreService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  FirebaseFirestore get firestore => _firestore;

  String get requireUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('User login nahi hai. Kripya pehle Google se login karein.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> userCollection(String uid, String name) {
    return _firestore.collection('users').doc(uid).collection(name);
  }

  CollectionReference<Map<String, dynamic>> currentUserCollection(String name) {
    return userCollection(requireUid, name);
  }

  /// Subscribes to [authStateChanges] (distinct by uid) and switches the inner
  /// Firestore stream whenever the user signs in, signs out, or switches accounts.
  Stream<List<T>> watchUserCollection<T>(
    String collectionName,
    Stream<List<T>> Function(CollectionReference<Map<String, dynamic>> col) mapper,
  ) {
    final controller = StreamController<List<T>>();
    StreamSubscription<User?>? authSub;
    StreamSubscription<List<T>>? innerSub;
    String? activeUid;
    bool initialized = false;

    void attachForUser(User? user) {
      final newUid = user?.uid;
      if (initialized && newUid == activeUid) return;
      initialized = true;
      activeUid = newUid;

      innerSub?.cancel();
      innerSub = null;

      if (newUid == null || newUid.isEmpty) {
        if (!controller.isClosed) controller.add(<T>[]);
        return;
      }

      final col = userCollection(newUid, collectionName);
      innerSub = mapper(col).listen(
        (data) {
          if (!controller.isClosed) controller.add(data);
        },
        onError: (err, st) {
          if (!controller.isClosed) controller.addError(err, st);
        },
      );
    }

    controller.onListen = () {
      attachForUser(_auth.currentUser);
      authSub = _auth.authStateChanges().listen(
        attachForUser,
        onError: (err, st) {
          if (!controller.isClosed) controller.addError(err, st);
        },
      );
    };

    controller.onCancel = () async {
      await innerSub?.cancel();
      await authSub?.cancel();
    };

    return controller.stream;
  }
}
