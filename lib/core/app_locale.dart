import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ключ SharedPreferences — код мови: `uk` або `en`.
const String kAppLocalePrefsKey = 'app_locale_code';

class AppLocaleController extends ChangeNotifier {
  AppLocaleController(this._prefs) {
    final code = _prefs.getString(kAppLocalePrefsKey);
    _locale = code == 'en' ? const Locale('en') : const Locale('uk');
  }

  final SharedPreferences _prefs;
  late Locale _locale;

  Locale get locale => _locale;

  Future<void> setLocale(Locale value) async {
    final code = value.languageCode;
    if (code != 'en' && code != 'uk') return;
    final next = Locale(code);
    if (_locale == next) return;
    _locale = next;
    await _prefs.setString(kAppLocalePrefsKey, code);
    notifyListeners();
  }
}

class AppLocaleScope extends InheritedWidget {
  const AppLocaleScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final AppLocaleController controller;

  static AppLocaleController of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppLocaleScope>();
    assert(scope != null, 'AppLocaleScope не знайдено у дереві віджетів');
    return scope!.controller;
  }

  @override
  bool updateShouldNotify(AppLocaleScope oldWidget) =>
      controller.locale != oldWidget.controller.locale;
}
