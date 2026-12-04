import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum DeviceAccessStatus {
  approved,
  trialActive,
  trialExpired,
  blocked,
  clockTampered,
}

class DeviceAccessModel extends Equatable {
  final String deviceId;
  final String deviceModel;
  final String firstEmail;
  final String lastEmail;
  final bool isApproved;
  final bool isBlocked;
  final DateTime trialEndsAt;
  final bool clockTampered;
  final bool authRevoked;
  final bool activationRequested;
  final String requestPhone;
  final String requestName;

  const DeviceAccessModel({
    required this.deviceId,
    required this.deviceModel,
    this.firstEmail = '',
    this.lastEmail = '',
    this.isApproved = false,
    this.isBlocked = false,
    required this.trialEndsAt,
    this.clockTampered = false,
    this.authRevoked = false,
    this.activationRequested = false,
    this.requestPhone = '',
    this.requestName = '',
  });

  int get trialDaysRemaining {
    final now = DateTime.now();
    final diff = trialEndsAt.difference(now);
    if (diff.isNegative) return 0;
    // Ceiling in days so 6d 5h shows 7 days left, <24h shows 1 day left
    return (diff.inMinutes / (24 * 60)).ceil().clamp(0, 365);
  }

  DeviceAccessStatus get status {
    if (authRevoked || isBlocked) {
      return DeviceAccessStatus.blocked;
    }
    if (isApproved) {
      return DeviceAccessStatus.approved;
    }
    if (clockTampered) {
      return DeviceAccessStatus.clockTampered;
    }
    if (DateTime.now().isAfter(trialEndsAt)) {
      return DeviceAccessStatus.trialExpired;
    }
    return DeviceAccessStatus.trialActive;
  }

  bool get hasAccess =>
      status == DeviceAccessStatus.approved ||
      status == DeviceAccessStatus.trialActive;

  factory DeviceAccessModel.fromMap(Map<String, dynamic> map, String deviceId,
      {bool clockTampered = false, bool authRevoked = false}) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return DeviceAccessModel(
      deviceId: deviceId,
      deviceModel: (map['deviceModel'] ?? '') as String,
      firstEmail: (map['firstEmail'] ?? '') as String,
      lastEmail: (map['lastEmail'] ?? '') as String,
      isApproved: (map['isApproved'] ?? false) as bool,
      isBlocked: (map['isBlocked'] ?? false) as bool,
      trialEndsAt: parseDate(map['trialEndsAt']),
      clockTampered: clockTampered,
      authRevoked: authRevoked,
      activationRequested: (map['activationRequested'] ?? false) as bool,
      requestPhone: (map['requestPhone'] ?? '') as String,
      requestName: (map['requestName'] ?? '') as String,
    );
  }

  DeviceAccessModel copyWith({
    bool? activationRequested,
    String? requestPhone,
    String? requestName,
  }) {
    return DeviceAccessModel(
      deviceId: deviceId,
      deviceModel: deviceModel,
      firstEmail: firstEmail,
      lastEmail: lastEmail,
      isApproved: isApproved,
      isBlocked: isBlocked,
      trialEndsAt: trialEndsAt,
      clockTampered: clockTampered,
      authRevoked: authRevoked,
      activationRequested: activationRequested ?? this.activationRequested,
      requestPhone: requestPhone ?? this.requestPhone,
      requestName: requestName ?? this.requestName,
    );
  }

  @override
  List<Object?> get props => [
        deviceId,
        deviceModel,
        firstEmail,
        lastEmail,
        isApproved,
        isBlocked,
        trialEndsAt,
        clockTampered,
        authRevoked,
        activationRequested,
        requestPhone,
        requestName,
      ];
}
