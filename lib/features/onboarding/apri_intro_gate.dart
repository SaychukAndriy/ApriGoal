import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/notification_service.dart';

/// Одноразовий показ екрану знайомства з Apri після онбордингу.
class ApriIntroGate {
  ApriIntroGate(this._prefs);

  /// Ключ SharedPreferences разом із [OnboardingGate.prefsKeyCompleted].
  static const prefsKeyIntroDone = 'apri_intro_done';

  final SharedPreferences _prefs;

  static Future<ApriIntroGate> load() async {
    final p = await SharedPreferences.getInstance();
    return ApriIntroGate(p);
  }

  bool get completed => _prefs.getBool(prefsKeyIntroDone) ?? false;

  Future<void> markCompleted() async {
    await _prefs.setBool(prefsKeyIntroDone, true);
  }

  /// Завершення знайомства з Apri: дозвіл на сповіщення + розклад з prefs.
  Future<void> completeWithNotificationPermission() async {
    await markCompleted();
    await NotificationService.instance.requestPermission();
    await NotificationService.instance.applySavedSchedules(_prefs);
  }
}