import 'package:shared_preferences/shared_preferences.dart';

/// Останні 5 пошукових запитів продуктів.
abstract final class FoodSearchHistory {
  static const prefsKey = 'food_search_history';

  static Future<List<String>> load() async {
    final p = await SharedPreferences.getInstance();
    return p.getStringList(prefsKey) ?? [];
  }

  static Future<void> recordQuery(String raw) async {
    final term = raw.trim();
    if (term.length < 2) return;
    final p = await SharedPreferences.getInstance();
    final prev = p.getStringList(prefsKey) ?? [];
    final next = [
      term,
      ...prev.where((e) => e.toLowerCase() != term.toLowerCase()),
    ].take(5).toList();
    await p.setStringList(prefsKey, next);
  }
}
