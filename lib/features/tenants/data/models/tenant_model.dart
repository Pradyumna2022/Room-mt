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
  final String businessType;
  final String planDuration;
  final String shift;
  final String lastAttendanceDate;
  final String slotHours;
  final String slotTiming;
  final String workerRole;
  final Map<String, String> attendanceLog;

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
    this.businessType = 'room_pg',
    this.planDuration = '',
    this.shift = '',
    this.lastAttendanceDate = '',
    this.slotHours = '',
    this.slotTiming = '',
    this.workerRole = '',
    this.attendanceLog = const {},
  }) : createdAt = createdAt ?? checkInDate;

  static String todayKey() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Returns today's attendance status: 'full', 'half', or 'absent'.
  String get todayAttendance {
    final key = todayKey();
    final logged = attendanceLog[key];
    if (logged == 'full' || logged == 'half' || logged == 'absent') {
      return logged!;
    }
    return lastAttendanceDate == key ? 'full' : 'absent';
  }

  bool get isPresentToday => todayAttendance != 'absent';

  /// Total weighted days logged ('full' = 1.0, 'half' = 0.5).
  double get totalAttendanceDays {
    double sum = 0.0;
    for (final v in attendanceLog.values) {
      if (v == 'full') {
        sum += 1.0;
      } else if (v == 'half') {
        sum += 0.5;
      }
    }
    return sum;
  }

  /// Civil Labour mode: monthlyRent stores daily wage rate.
  double get labourEarnedAmount => totalAttendanceDays * monthlyRent;

  /// Civil Labour mode: paidAmount stores advance/kharchi given.
  double get labourBalanceDue =>
      (labourEarnedAmount - paidAmount).clamp(0.0, 9999999.0);

  TenantModel withAttendanceToday(String status) {
    final key = todayKey();
    final nextLog = Map<String, String>.from(attendanceLog);
    if (status == 'absent') {
      nextLog.remove(key);
    } else {
      nextLog[key] = status;
    }
    return copyWith(
      lastAttendanceDate: status == 'absent' ? '' : key,
      attendanceLog: nextLog,
    );
  }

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
    String? businessType,
    String? planDuration,
    String? shift,
    String? lastAttendanceDate,
    String? slotHours,
    String? slotTiming,
    String? workerRole,
    Map<String, String>? attendanceLog,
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
      businessType: businessType ?? this.businessType,
      planDuration: planDuration ?? this.planDuration,
      shift: shift ?? this.shift,
      lastAttendanceDate: lastAttendanceDate ?? this.lastAttendanceDate,
      slotHours: slotHours ?? this.slotHours,
      slotTiming: slotTiming ?? this.slotTiming,
      workerRole: workerRole ?? this.workerRole,
      attendanceLog: attendanceLog ?? this.attendanceLog,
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
      'businessType': businessType,
      'planDuration': planDuration,
      'shift': shift,
      'lastAttendanceDate': lastAttendanceDate,
      'slotHours': slotHours,
      'slotTiming': slotTiming,
      'workerRole': workerRole,
      'attendanceLog': attendanceLog,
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
      businessType: (map['businessType'] as String?)?.isNotEmpty == true
          ? map['businessType'] as String
          : 'room_pg',
      planDuration: map['planDuration']?.toString() ?? '',
      shift: map['shift']?.toString() ?? '',
      lastAttendanceDate: map['lastAttendanceDate']?.toString() ?? '',
      slotHours: map['slotHours']?.toString() ?? '',
      slotTiming: map['slotTiming']?.toString() ?? '',
      workerRole: map['workerRole']?.toString() ?? '',
      attendanceLog: map['attendanceLog'] is Map
          ? Map<String, String>.from(
              (map['attendanceLog'] as Map).map(
                (k, v) => MapEntry(k.toString(), v.toString()),
              ),
            )
          : const {},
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
        businessType,
        planDuration,
        shift,
        lastAttendanceDate,
        slotHours,
        slotTiming,
        workerRole,
        attendanceLog,
      ];
}
