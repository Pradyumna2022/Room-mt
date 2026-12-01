import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class PaymentModel extends Equatable {
  final String id;
  final String tenantId;
  final String tenantName;
  final String roomId;
  final String roomNumber;
  final double amount;
  final DateTime paymentDate;
  final String paymentMode; // Cash, UPI, Online
  final DateTime cycleStartDate;
  final DateTime cycleEndDate;
  final String remarks;

  const PaymentModel({
    required this.id,
    required this.tenantId,
    required this.tenantName,
    required this.roomId,
    required this.roomNumber,
    required this.amount,
    required this.paymentDate,
    required this.paymentMode,
    required this.cycleStartDate,
    required this.cycleEndDate,
    this.remarks = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tenantId': tenantId,
      'tenantName': tenantName,
      'roomId': roomId,
      'roomNumber': roomNumber,
      'amount': amount,
      'paymentDate': Timestamp.fromDate(paymentDate),
      'paymentMode': paymentMode,
      'cycleStartDate': Timestamp.fromDate(cycleStartDate),
      'cycleEndDate': Timestamp.fromDate(cycleEndDate),
      'remarks': remarks,
    };
  }

  factory PaymentModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return PaymentModel(
      id: docId,
      tenantId: map['tenantId'] ?? '',
      tenantName: map['tenantName'] ?? '',
      roomId: map['roomId'] ?? '',
      roomNumber: map['roomNumber'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      paymentDate: parseDate(map['paymentDate']),
      paymentMode: map['paymentMode'] ?? 'Cash',
      cycleStartDate: parseDate(map['cycleStartDate']),
      cycleEndDate: parseDate(map['cycleEndDate']),
      remarks: map['remarks'] ?? '',
    );
  }

  @override
  List<Object?> get props => [
        id,
        tenantId,
        tenantName,
        roomId,
        roomNumber,
        amount,
        paymentDate,
        paymentMode,
        cycleStartDate,
        cycleEndDate,
        remarks,
      ];
}
