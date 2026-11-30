import '../data/ua_food_database.dart';
import '../models/food_item_model.dart';

/// Пошук по локальній українській базі (без мережі).
class LocalFoodService {
  /// Стабільний хеш для id без колізій між сеансами.
  static int _stableId(String key) {
    var h = 0;
    for (final u in key.codeUnits) {
      h = (h * 31 + u) & 0x7fffffff;
    }
    return h;
  }

  List<FoodItemModel> searchFoods(String query) {
    if (query.trim().length < 2) return [];

    final q = query.trim().toLowerCase();

    final results = kUaFoods
        .where((f) => f.name.toLowerCase().contains(q))
        .map((f) {
          final sid = _stableId('${f.name}|${f.category}');
          return FoodItemModel(
            id: 'local_$sid',
            name: f.name,
            brand: null,
            imageUrl: null,
            servingSize: '100г',
            kcalPer100g: f.kcal,
            proteinPer100g: f.prot,
            fatPer100g: f.fat,
            carbsPer100g: f.carbs,
            source: 'local',
            emoji: f.emoji,
          );
        })
        .toList();

    results.sort((a, b) {
      final aStarts = a.name.toLowerCase().startsWith(q) ? 0 : 1;
      final bStarts = b.name.toLowerCase().startsWith(q) ? 0 : 1;
      if (aStarts != bStarts) return aStarts.compareTo(bStarts);
      return a.name.length.compareTo(b.name.length);
    });

    const maxResults = 80;
    if (results.length > maxResults) {
      return results.sublist(0, maxResults);
    }
    return results;
  }
}
