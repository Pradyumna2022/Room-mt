import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentmt/core/utils/billing_cycle_helper.dart';
import 'package:rentmt/features/billing/data/models/payment_model.dart';
import 'package:rentmt/features/tenants/data/models/tenant_model.dart';

class TenantRepository {
  final FirebaseFirestore _firestore;

  TenantRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _tenantsCollection =>
      _firestore.collection('tenants');

  CollectionReference<Map<String, dynamic>> get _paymentsCollection =>
      _firestore.collection('payments');

  CollectionReference<Map<String, dynamic>> get _roomsCollection =>
      _firestore.collection('rooms');

  Stream<List<TenantModel>> getTenantsStream() {
    return _tenantsCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => TenantModel.fromMap(doc.data(), doc.id))
          .toList()
        // Last added kirayedar always stays on top
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  Stream<List<TenantModel>> getTenantsByRoomStream(String roomId) {
    return _tenantsCollection
        .where('roomId', isEqualTo: roomId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TenantModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<void> addTenant(TenantModel tenant) async {
    final docRef = _tenantsCollection.doc();
    final newTenant = tenant.copyWith(id: docRef.id);
    await docRef.set(newTenant.toMap());

    // Safely update or create room without failing the tenant save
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

    // Safely update room occupancy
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
    final batch = _firestore.batch();

    // 1. Save payment record
    final paymentDocRef = _paymentsCollection.doc();
    batch.set(paymentDocRef, payment.toMap());

    // 2. Update kirayedar financial status
    final double newPaidTotal;
    final double newDueAmount;
    DateTime newNextDueDate = tenant.nextDueDate;

    if (advanceCycle) {
      // Starting next calendar month cycle (e.g. 30/12 -> 30/01)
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
    return _paymentsCollection
        .orderBy('paymentDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => PaymentModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }
}
