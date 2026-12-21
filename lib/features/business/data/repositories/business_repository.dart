import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/business_type.dart';

class BusinessRepository {
  static const String _prefPrefix = 'roomp_business_type_';
  static const String pendingBusinessKey = 'managex_pending_business_type';
  static const String onboardingDoneKey = 'managex_onboarding_done';

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  BusinessRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String _prefKey(String? uid) => '$_prefPrefix${uid ?? 'default'}';

  Future<SharedPreferences?> _safePrefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  Future<BusinessType?> loadBusinessType() async {
    final user = _auth.currentUser;
    final prefs = await _safePrefs();
    final key = _prefKey(user?.uid);

    final cached = BusinessType.fromStorageKey(prefs?.getString(key));
    if (cached != null) return cached;

    if (user == null) return null;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 5));
      final remoteKey = doc.data()?['businessType'] as String?;
      final remoteType = BusinessType.fromStorageKey(remoteKey);
      if (remoteType != null) {
        await prefs?.setString(key, remoteType.storageKey);
        return remoteType;
      }
    } catch (_) {
      // Offline or missing doc — check pending onboarding selection below.
    }

    // Apply pre-login onboarding choice if user just logged in for the first time
    final pending = BusinessType.fromStorageKey(
      prefs?.getString(pendingBusinessKey),
    );
    if (pending != null) {
      await saveBusinessType(pending);
      return pending;
    }

    return null;
  }

  Future<void> savePendingOnboardingBusiness(BusinessType type) async {
    final prefs = await _safePrefs();
    await prefs?.setString(pendingBusinessKey, type.storageKey);
    await prefs?.setBool(onboardingDoneKey, true);
  }

  static Future<bool> isOnboardingDone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(onboardingDoneKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveBusinessType(BusinessType type) async {
    final user = _auth.currentUser;
    final prefs = await _safePrefs();
    final key = _prefKey(user?.uid);

    await prefs?.setString(key, type.storageKey);

    if (user != null) {
      try {
        await _firestore.collection('users').doc(user.uid).set({
          'businessType': type.storageKey,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true)).timeout(const Duration(seconds: 6));
      } catch (_) {
        // Already cached locally in SharedPreferences; syncs next time online.
      }
    }
  }
}
