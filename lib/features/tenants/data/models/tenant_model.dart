import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class TenantModel extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String roomId;
  final String roomNumber;
  final double monthlyRent;
  final double securityDeposit;
  final DateTime checkInDate;
  final DateTime? lastPaidDate;
  final DateTime nextDueDate;
  final double paidAmount;
  final double dueAmount;
  final bool isActive;
  final String meterReading;
  final String notes;
  final DateTime createdAt;

  const TenantModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.roomId,
    required this.roomNumber,
    required this.monthlyRent,
    required this.securityDeposit,
    required this.checkInDate,
    this.lastPaidDate,
    required this.nextDueDate,
    this.paidAmount = 0.0,
    this.dueAmount = 0.0,
    this.isActive = true,
    this.meterReading = '',
    this.notes = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? checkInDate;

  TenantModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? roomId,
    String? roomNumber,
    double? monthlyRent,
    double? securityDeposit,
    DateTime? checkInDate,
    DateTime? lastPaidDate,
    DateTime? nextDueDate,
    double? paidAmount,
    double? dueAmount,
    bool? isActive,
    String? meterReading,
    String? notes,
    DateTime? createdAt,
  }) {
    return TenantModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      roomId: roomId ?? this.roomId,
      roomNumber: roomNumber ?? this.roomNumber,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      checkInDate: checkInDate ?? this.checkInDate,
      lastPaidDate: lastPaidDate ?? this.lastPaidDate,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      paidAmount: paidAmount ?? this.paidAmount,
      dueAmount: dueAmount ?? this.dueAmount,
      isActive: isActive ?? this.isActive,
      meterReading: meterReading ?? this.meterReading,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'roomId': roomId,
      'roomNumber': roomNumber,
      'monthlyRent': monthlyRent,
      'securityDeposit': securityDeposit,
      'checkInDate': Timestamp.fromDate(checkInDate),
      'lastPaidDate': lastPaidDate != null ? Timestamp.fromDate(lastPaidDate!) : null,
      'nextDueDate': Timestamp.fromDate(nextDueDate),
      'paidAmount': paidAmount,
      'dueAmount': dueAmount,
      'isActive': isActive,
      'meterReading': meterReading,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory TenantModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    final checkIn = parseDate(map['checkInDate']);
    final created = map['createdAt'] != null ? parseDate(map['createdAt']) : checkIn;

    return TenantModel(
      id: docId,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      roomId: map['roomId'] ?? '',
      roomNumber: map['roomNumber'] ?? '',
      monthlyRent: (map['monthlyRent'] ?? 0.0).toDouble(),
      securityDeposit: (map['securityDeposit'] ?? 0.0).toDouble(),
      checkInDate: checkIn,
      lastPaidDate: map['lastPaidDate'] != null ? parseDate(map['lastPaidDate']) : null,
      nextDueDate: parseDate(map['nextDueDate']),
      paidAmount: (map['paidAmount'] ?? 0.0).toDouble(),
      dueAmount: (map['dueAmount'] ?? 0.0).toDouble(),
      isActive: map['isActive'] ?? true,
      meterReading: map['meterReading']?.toString() ?? '',
      notes: map['notes'] ?? '',
      createdAt: created,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        roomId,
        roomNumber,
        monthlyRent,
        securityDeposit,
        checkInDate,
        lastPaidDate,
        nextDueDate,
        paidAmount,
        dueAmount,
        isActive,
        meterReading,
        notes,
        createdAt,
      ];
}
