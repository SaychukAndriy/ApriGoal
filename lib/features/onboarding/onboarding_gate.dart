import 'package:shared_preferences/shared_preferences.dart';

class OnboardingGate {
  OnboardingGate(this._prefs);

  /// Ключ SharedPreferences разом із [ApriIntroGate.prefsKeyIntroDone].
  static const prefsKeyCompleted = 'onboarding_completed';

  static const _legacyKey = 'ap_onboarding_done_v1';

  final SharedPreferences _prefs;

  static Future<OnboardingGate> load() async {
    final p = await SharedPreferences.getInstance();
    final gate = OnboardingGate(p);
    if (p.getBool(_legacyKey) == true && p.getBool(prefsKeyCompleted) != true) {
      await p.setBool(prefsKeyCompleted, true);
    }
    return gate;
  }

  bool get completed => _prefs.getBool(prefsKeyCompleted) ?? false;

  /// Після авторизації: чи показувати квіз `/onboarding` (поки [completed] == false).
  bool get needsOnboarding => !completed;

  Future<void> setCompleted() async {
    await _prefs.setBool(prefsKeyCompleted, true);
  }
}
