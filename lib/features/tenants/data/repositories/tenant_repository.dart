import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rentmt/core/services/user_firestore_service.dart';
import 'package:rentmt/core/utils/billing_cycle_helper.dart';
import 'package:rentmt/features/billing/data/models/payment_model.dart';
import 'package:rentmt/features/tenants/data/models/tenant_model.dart';

class TenantRepository {
  final UserFirestoreService _userFirestore;

  TenantRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    UserFirestoreService? userFirestore,
  }) : _userFirestore = userFirestore ??
            UserFirestoreService(firestore: firestore, auth: auth);

  CollectionReference<Map<String, dynamic>> get _tenantsCollection =>
      _userFirestore.currentUserCollection('tenants');

  CollectionReference<Map<String, dynamic>> get _paymentsCollection =>
      _userFirestore.currentUserCollection('payments');

  CollectionReference<Map<String, dynamic>> get _roomsCollection =>
      _userFirestore.currentUserCollection('rooms');

  Stream<List<TenantModel>> getTenantsStream() {
    return _userFirestore.watchUserCollection('tenants', (col) {
      return col.snapshots().map((snapshot) {
        return snapshot.docs
            .map((doc) => TenantModel.fromMap(doc.data(), doc.id))
            .toList()
          // Last added kirayedar always stays on top
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      });
    });
  }

  Stream<List<TenantModel>> getTenantsByRoomStream(String roomId) {
    return _userFirestore.watchUserCollection('tenants', (col) {
      return col
          .where('roomId', isEqualTo: roomId)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => TenantModel.fromMap(doc.data(), doc.id))
            .toList();
      });
    });
  }

  Future<void> addTenant(TenantModel tenant) async {
    final docRef = _tenantsCollection.doc();
    final newTenant = tenant.copyWith(id: docRef.id);
    await docRef.set(newTenant.toMap());

    // Safely update or create user-scoped room without failing the tenant save
    if (tenant.roomId.isNotEmpty) {
      try {
        final roomRef = _roomsCollection.doc(tenant.roomId);
        await roomRef.set({
          'roomNumber': tenant.roomNumber,
          'capacity': 2,
          'rentPerPerson': tenant.monthlyRent,
          'currentOccupantsCount': FieldValue.increment(1),
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  Future<void> updateTenant(TenantModel tenant) async {
    await _tenantsCollection.doc(tenant.id).update(tenant.toMap());
  }

  Future<void> deleteTenant(String tenantId, String roomId) async {
    await _tenantsCollection.doc(tenantId).delete();

    // Safely update user-scoped room occupancy
    if (roomId.isNotEmpty) {
      try {
        final roomRef = _roomsCollection.doc(roomId);
        await roomRef.set({
          'currentOccupantsCount': FieldValue.increment(-1),
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  Future<void> recordPayment({
    required PaymentModel payment,
    required TenantModel tenant,
    bool advanceCycle = false,
  }) async {
    final batch = _userFirestore.firestore.batch();

    // 1. Save payment record under current user's payments subcollection
    final paymentDocRef = _paymentsCollection.doc();
    batch.set(paymentDocRef, payment.toMap());

    // 2. Update kirayedar financial status under current user's tenants subcollection
    final double newPaidTotal;
    final double newDueAmount;
    DateTime newNextDueDate = tenant.nextDueDate;

    if (advanceCycle) {
      newNextDueDate = BillingCycleHelper.addOneMonth(tenant.nextDueDate);
      newPaidTotal = payment.amount;
      newDueAmount = tenant.monthlyRent > 0
          ? (tenant.monthlyRent - payment.amount).clamp(0.0, 999999.0)
          : 0.0;
    } else {
      newPaidTotal = tenant.paidAmount + payment.amount;
      newDueAmount = tenant.monthlyRent > 0
          ? (tenant.monthlyRent - newPaidTotal).clamp(0.0, 999999.0)
          : (tenant.dueAmount - payment.amount).clamp(0.0, 999999.0);
    }

    final tenantRef = _tenantsCollection.doc(tenant.id);
    batch.update(tenantRef, {
      'paidAmount': newPaidTotal,
      'dueAmount': newDueAmount,
      'lastPaidDate': Timestamp.fromDate(payment.paymentDate),
      'nextDueDate': Timestamp.fromDate(newNextDueDate),
    });

    await batch.commit();
  }

  Stream<List<PaymentModel>> getPaymentsStream() {
    return _userFirestore.watchUserCollection('payments', (col) {
      return col
          .orderBy('paymentDate', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => PaymentModel.fromMap(doc.data(), doc.id))
            .toList();
      });
    });
  }
}
