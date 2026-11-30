import 'package:flutter/foundation.dart';

import '../models/food_item_model.dart';
import 'local_food_service.dart';
import 'open_food_facts_service.dart';

/// Спочатку локальна українська база, далі Open Food Facts для позицій без збігу.
class CombinedFoodService {
  CombinedFoodService(this._local, this._off);

  final LocalFoodService _local;
  final OpenFoodFactsService _off;

  final Map<String, List<FoodItemModel>> _cache = {};

  static String _dedupePrefix(String name, int maxLen) {
    final lower = name.toLowerCase().trim();
    if (lower.isEmpty) return '';
    final end = lower.length < maxLen ? lower.length : maxLen;
    return lower.substring(0, end);
  }

  Future<List<FoodItemModel>> searchFoods(String query) async {
    final key = query.trim().toLowerCase();
    debugPrint('CombinedFoodService: searching "$key"');

    if (_cache.containsKey(key)) {
      debugPrint('Cache hit: ${_cache[key]!.length} results');
      return List<FoodItemModel>.from(_cache[key]!);
    }

    final localResults = _local.searchFoods(query);
    final offResults =
        await _off.searchFoods(query).catchError((_) => <FoodItemModel>[]);

    debugPrint('Local: ${localResults.length}, OFF: ${offResults.length}');

    final seen = <String>{};
    final combined = <FoodItemModel>[];

    void tryAdd(FoodItemModel item, {required bool applyOffFilters}) {
      if (applyOffFilters) {
        final kcal = item.kcalPer100g ?? 0;
        if (kcal <= 0) return;
        if (item.name.length > 60) return;
      }
      final k = _dedupePrefix(item.name, 25);
      if (k.isEmpty) return;
      if (seen.add(k)) combined.add(item);
    }

    for (final item in localResults) {
      tryAdd(item, applyOffFilters: false);
    }
    for (final item in offResults) {
      tryAdd(item, applyOffFilters: true);
    }

    final queryLower = query.trim().toLowerCase();
    combined.sort((a, b) {
      final aLoc = a.source == 'local' ? 0 : 1;
      final bLoc = b.source == 'local' ? 0 : 1;
      if (aLoc != bLoc) return aLoc.compareTo(bLoc);

      final aName = a.name.toLowerCase();
      final bName = b.name.toLowerCase();

      final aExact = aName == queryLower ? 0 : 1;
      final bExact = bName == queryLower ? 0 : 1;
      if (aExact != bExact) return aExact.compareTo(bExact);

      final aStarts = aName.startsWith(queryLower) ? 0 : 1;
      final bStarts = bName.startsWith(queryLower) ? 0 : 1;
      if (aStarts != bStarts) return aStarts.compareTo(bStarts);

      return a.name.length.compareTo(b.name.length);
    });

    if (_cache.length >= 50) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = List<FoodItemModel>.from(combined);

    return combined;
  }

  void clearCache() => _cache.clear();

  void clearFetchError() {}

  String? get lastFetchError => null;
}
