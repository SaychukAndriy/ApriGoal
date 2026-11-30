import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserSetupGate {
  UserSetupGate(this._prefs);

  /// Прапорець збереження після майстра налаштування (`setup_completed_{uid}`).
  static String prefsKeyForUid(String uid) => 'setup_completed_$uid';

  static const _legacyPrefix = 'ap_user_setup_done_';

  final SharedPreferences _prefs;

  static Future<UserSetupGate> load() async {
    final p = await SharedPreferences.getInstance();
    return UserSetupGate(p);
  }

  bool needsSetup = false;

  Future<void> syncFromCurrentUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      needsSetup = false;
      return;
    }
    final uid = user.uid;
    if (_prefs.getBool(prefsKeyForUid(uid)) ?? false) {
      needsSetup = false;
      return;
    }
    final legacy = _prefs.getBool('$_legacyPrefix$uid') ?? false;
    if (legacy) {
      await _prefs.setBool(prefsKeyForUid(uid), true);
      needsSetup = false;
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final data = doc.data();
      final hasProfile = data != null &&
          data['dailyCalories'] != null &&
          data['weightKg'] != null;
      needsSetup = !hasProfile;
    } catch (_) {
      needsSetup = true;
    }
  }

  Future<void> markCompleteForCurrentUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _prefs.setBool(prefsKeyForUid(user.uid), true);
    }
  }
}
