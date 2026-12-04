import 'dart:async';
import 'package:android_id/android_id.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/device_access_model.dart';

class DeviceAccessRepository {
  static const int trialDurationDays = 7;

  static const String _prefDeviceIdKey = 'roomp_device_id';
  static const String _prefTrialEndsKey = 'roomp_trial_ends_ms';
  static const String _prefApprovedKey = 'roomp_device_approved';
  static const String _prefBlockedKey = 'roomp_device_blocked';
  static const String _prefLastSeenKey = 'roomp_last_seen_ms';

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  DeviceAccessRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _devicesCollection =>
      _firestore.collection('devices');

  Future<SharedPreferences?> _safePrefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  /// Fetches a hardware-backed persistent Device ID where possible
  /// (survives app uninstall/reinstall on Android via ANDROID_ID).
  Future<({String deviceId, String deviceModel})> getDeviceInfo() async {
    final prefs = await _safePrefs();
    final deviceInfo = DeviceInfoPlugin();
    String? rawId;
    String model = 'Unknown Device';

    try {
      if (kIsWeb) {
        final webInfo = await deviceInfo.webBrowserInfo;
        model = '${webInfo.browserName.name} (Web)';
        rawId = prefs?.getString(_prefDeviceIdKey);
        if (rawId == null || rawId.isEmpty) {
          rawId = 'web_${const Uuid().v4().replaceAll('-', '').substring(0, 16)}';
        }
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        try {
          rawId = await const AndroidId().getId().timeout(const Duration(seconds: 3));
        } catch (_) {}
        try {
          final android = await deviceInfo.androidInfo;
          model = '${android.brand} ${android.model}'.trim();
        } catch (_) {}
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        try {
          final ios = await deviceInfo.iosInfo;
          rawId = ios.identifierForVendor;
          model = ios.utsname.machine;
        } catch (_) {}
      }
    } catch (_) {}

    rawId ??= prefs?.getString(_prefDeviceIdKey);
    if (rawId == null || rawId.isEmpty) {
      rawId = 'dev_${const Uuid().v4().replaceAll('-', '').substring(0, 16)}';
    }

    final safeId = rawId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    try {
      await prefs?.setString(_prefDeviceIdKey, safeId);
    } catch (_) {}
    return (deviceId: safeId, deviceModel: model);
  }

  /// Detects if the user turned their phone clock backward to bypass trial expiry.
  Future<bool> _checkAndRecordClock(SharedPreferences? prefs) async {
    if (prefs == null) return false;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final lastSeenMs = prefs.getInt(_prefLastSeenKey);
    // Allow 1-hour tolerance for timezone/DST adjustments
    if (lastSeenMs != null && nowMs < lastSeenMs - 3600000) {
      return true;
    }
    if (lastSeenMs == null || nowMs > lastSeenMs) {
      await prefs.setInt(_prefLastSeenKey, nowMs);
    }
    return false;
  }

  /// Verifies with Firebase Auth server if user was disabled/deleted in Console.
  Future<bool> _isAuthDisabled(User user) async {
    try {
      await user.reload().timeout(const Duration(seconds: 4));
      await user.getIdToken(true).timeout(const Duration(seconds: 4));
      return false;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-disabled' ||
          e.code == 'user-not-found' ||
          e.code == 'invalid-user-token') {
        return true;
      }
      return false;
    } catch (_) {
      // Offline or timeout — rely on cached + Firestore device state
      return false;
    }
  }

  Future<void> _cacheLocally(SharedPreferences? prefs, DeviceAccessModel model) async {
    if (prefs == null) return;
    await prefs.setInt(_prefTrialEndsKey, model.trialEndsAt.millisecondsSinceEpoch);
    await prefs.setBool(_prefApprovedKey, model.isApproved);
    await prefs.setBool(_prefBlockedKey, model.isBlocked);
  }

  DeviceAccessModel _fallbackFromPrefs(
    SharedPreferences? prefs,
    String deviceId,
    String deviceModel, {
    required bool clockTampered,
    required bool authRevoked,
  }) {
    final cachedEndsMs = prefs?.getInt(_prefTrialEndsKey);
    final trialEndsAt = cachedEndsMs != null
        ? DateTime.fromMillisecondsSinceEpoch(cachedEndsMs)
        : DateTime.now().add(const Duration(days: trialDurationDays));

    return DeviceAccessModel(
      deviceId: deviceId,
      deviceModel: deviceModel,
      isApproved: prefs?.getBool(_prefApprovedKey) ?? false,
      isBlocked: prefs?.getBool(_prefBlockedKey) ?? false,
      trialEndsAt: trialEndsAt,
      clockTampered: clockTampered,
      authRevoked: authRevoked,
    );
  }

  /// Ensures `devices/{deviceId}` exists in Firestore for this hardware device
  /// and returns a real-time stream of its access status without blocking UI.
  Stream<DeviceAccessModel> watchDeviceAccess() async* {
    final user = _auth.currentUser;
    final info = await getDeviceInfo();
    final prefs = await _safePrefs();
    final clockTampered = await _checkAndRecordClock(prefs);

    // Emit cached/optimistic state IMMEDIATELY so UI never freezes on spinner
    final initialState = _fallbackFromPrefs(
      prefs,
      info.deviceId,
      info.deviceModel,
      clockTampered: clockTampered,
      authRevoked: false,
    );
    yield initialState;

    if (user == null) return;

    final authRevoked = await _isAuthDisabled(user);
    if (authRevoked) {
      await prefs?.setBool(_prefBlockedKey, true);
      yield DeviceAccessModel(
        deviceId: info.deviceId,
        deviceModel: info.deviceModel,
        lastEmail: user.email ?? '',
        isBlocked: true,
        trialEndsAt: DateTime.now(),
        clockTampered: clockTampered,
        authRevoked: true,
      );
      return;
    }

    final docRef = _devicesCollection.doc(info.deviceId);

    // Register or update device document in background/with short timeout
    try {
      final snapshot = await docRef.get().timeout(const Duration(seconds: 5));
      if (!snapshot.exists) {
        final trialEnd = DateTime.now().add(const Duration(days: trialDurationDays));
        await docRef.set({
          'deviceId': info.deviceId,
          'deviceModel': info.deviceModel,
          'firstUid': user.uid,
          'firstEmail': user.email ?? '',
          'lastUid': user.uid,
          'lastEmail': user.email ?? '',
          'trialStartedAt': FieldValue.serverTimestamp(),
          'trialEndsAt': Timestamp.fromDate(trialEnd),
          'isApproved': false,
          'isBlocked': false,
          'createdAt': FieldValue.serverTimestamp(),
          'lastActiveAt': FieldValue.serverTimestamp(),
        }).timeout(const Duration(seconds: 5));
      } else {
        await docRef.update({
          'lastUid': user.uid,
          'lastEmail': user.email ?? '',
          'deviceModel': info.deviceModel,
          'lastActiveAt': FieldValue.serverTimestamp(),
        }).timeout(const Duration(seconds: 5));
      }
    } catch (_) {
      // Offline, timeout, or permission-restricted update — continue to snapshot stream
    }

    try {
      await for (final doc in docRef.snapshots()) {
        final latestTampered = await _checkAndRecordClock(prefs);
        if (!doc.exists || doc.data() == null) {
          yield _fallbackFromPrefs(
            prefs,
            info.deviceId,
            info.deviceModel,
            clockTampered: latestTampered,
            authRevoked: false,
          );
          continue;
        }

        final model = DeviceAccessModel.fromMap(
          doc.data()!,
          info.deviceId,
          clockTampered: latestTampered,
          authRevoked: false,
        );
        await _cacheLocally(prefs, model);
        yield model;
      }
    } catch (_) {
      yield _fallbackFromPrefs(
        prefs,
        info.deviceId,
        info.deviceModel,
        clockTampered: clockTampered,
        authRevoked: false,
      );
    }
  }

  /// Submits a 1-tap activation request with the user's 10-digit phone number
  /// directly to Firestore `devices/{deviceId}` so the admin can call and approve.
  Future<void> submitActivationRequest({
    required String phone,
    String? name,
  }) async {
    final user = _auth.currentUser;
    final info = await getDeviceInfo();
    final trimmedPhone = phone.trim();
    final trimmedName = (name != null && name.trim().isNotEmpty)
        ? name.trim()
        : (user?.displayName ?? '');

    await _devicesCollection.doc(info.deviceId).set({
      'deviceId': info.deviceId,
      'deviceModel': info.deviceModel,
      'lastUid': user?.uid ?? '',
      'lastEmail': user?.email ?? '',
      'activationRequested': true,
      'requestPhone': trimmedPhone,
      'requestName': trimmedName,
      'requestedAt': FieldValue.serverTimestamp(),
      'lastActiveAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)).timeout(const Duration(seconds: 8));
  }
}
