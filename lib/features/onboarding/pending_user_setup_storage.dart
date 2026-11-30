import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/user_setup_data.dart';
import 'user_setup_gate.dart';

/// Чернетка профілю до реєстрації; після входу — залиття в Firestore.
abstract final class PendingUserSetupStorage {
  static const _key = 'pending_user_setup_json';

  static Future<void> save(UserSetupData data) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, data.serialize());
  }

  static Future<UserSetupData?> load() async {
    final p = await SharedPreferences.getInstance();
    return UserSetupData.tryParse(p.getString(_key));
  }

  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
  }

  /// Викликати після авторизації (наприклад, у GoRouter refresh).
  static Future<void> flushToFirestoreIfNeeded() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null || raw.isEmpty) return;

    final data = UserSetupData.tryParse(raw);
    if (data == null) {
      await p.remove(_key);
      return;
    }

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
          {
            ...data.toFirestore(user.email, user.displayName),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );

    if (data.weightKg > 20 && data.weightKg < 400) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('weightLogs')
            .add({
          'weight': data.weightKg,
          'date': FieldValue.serverTimestamp(),
          'source': 'onboarding',
        });
      } catch (_) {}
    }

    final gate = await UserSetupGate.load();
    await gate.markCompleteForCurrentUser();
    await p.remove(_key);
  }
}
