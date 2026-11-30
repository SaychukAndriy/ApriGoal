import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/food_item_model.dart';

/// Пошук продуктів через USDA FoodData Central API.
class UsdaFoodService {
  UsdaFoodService({http.Client? client}) : _client = client ?? http.Client();

  // Pass your key with --dart-define=USDA_API_KEY=...; DEMO_KEY is USDA's public rate-limited key.
  static const _apiKey =
      String.fromEnvironment('USDA_API_KEY', defaultValue: 'DEMO_KEY');
  static const _baseUrl = 'https://api.nal.usda.gov/fdc/v1';

  final http.Client _client;

  /// Українська форма запиту → англійська для API.
  static const Map<String, String> _translations = {
    'яйце': 'egg',
    'яйця': 'egg',
    'курка': 'chicken',
    'куряча': 'chicken breast',
    'молоко': 'milk',
    'хліб': 'bread',
    'рис': 'rice',
    'гречка': 'buckwheat',
    'вівсянка': 'oatmeal',
    'яловичина': 'beef',
    'свинина': 'pork',
    'риба': 'fish',
    'лосось': 'salmon',
    'тунець': 'tuna',
    'творог': 'cottage cheese',
    'кефір': 'kefir',
    'сметана': 'sour cream',
    'картопля': 'potato',
    'морква': 'carrot',
    'капуста': 'cabbage',
    'помідор': 'tomato',
    'огірок': 'cucumber',
    'яблуко': 'apple',
    'банан': 'banana',
    'апельсин': 'orange',
    'макарони': 'pasta',
    'сир': 'cheese',
    'масло': 'butter',
    'олія': 'oil',
    'цукор': 'sugar',
    'горіх': 'walnut',
    'мигдаль': 'almond',
    'арахіс': 'peanut',
    'шоколад': 'chocolate',
    'індичка': 'turkey',
    'креветки': 'shrimp',
    'гриби': 'mushrooms',
    'часник': 'garlic',
    'цибуля': 'onion',
    'перець': 'pepper',
    'буряк': 'beetroot',
    'броколі': 'broccoli',
    'кабачок': 'zucchini',
    'баклажан': 'eggplant',
    'квасоля': 'beans',
    'сочевиця': 'lentils',
    'нут': 'chickpeas',
    'горох': 'peas',
    'кукурудза': 'corn',
    'полуниця': 'strawberry',
    'виноград': 'grape',
    'суниця': 'strawberry',
    'персик': 'peach',
    'груша': 'pear',
  };

  /// Англійська назва / фрагмент опису → українська для відображення.
  static const Map<String, String> _toUkrainian = {
    'egg': 'Яйце куряче',
    'eggs': 'Яйця курячі',
    'egg white': 'Білок яйця',
    'egg yolk': 'Жовток яйця',
    'chicken': 'Курка',
    'chicken breast': 'Куряча грудка',
    'chicken thigh': 'Куряче стегно',
    'turkey': 'Індичка',
    'beef': 'Яловичина',
    'pork': 'Свинина',
    'lamb': 'Баранина',
    'salmon': 'Лосось',
    'tuna': 'Тунець',
    'shrimp': 'Креветки',
    'herring': 'Оселедець',
    'mackerel': 'Скумбрія',
    'milk': 'Молоко',
    'butter': 'Масло вершкове',
    'cheese': 'Сир твердий',
    'cottage cheese': 'Творог',
    'sour cream': 'Сметана',
    'yogurt': 'Йогурт',
    'kefir': 'Кефір',
    'rice': 'Рис',
    'brown rice': 'Рис бурий',
    'oatmeal': 'Вівсянка',
    'oats': 'Вівсяні пластівці',
    'buckwheat': 'Гречка',
    'pasta': 'Макарони',
    'bread': 'Хліб',
    'white bread': 'Хліб білий',
    'potato': 'Картопля',
    'sweet potato': 'Батат',
    'tomato': 'Помідор',
    'cucumber': 'Огірок',
    'carrot': 'Морква',
    'onion': 'Цибуля',
    'garlic': 'Часник',
    'cabbage': 'Капуста',
    'broccoli': 'Броколі',
    'spinach': 'Шпинат',
    'mushroom': 'Гриби',
    'mushrooms': 'Гриби',
    'pepper': 'Перець',
    'zucchini': 'Кабачок',
    'eggplant': 'Баклажан',
    'beetroot': 'Буряк',
    'beet': 'Буряк',
    'corn': 'Кукурудза',
    'apple': 'Яблуко',
    'banana': 'Банан',
    'orange': 'Апельсин',
    'grape': 'Виноград',
    'grapes': 'Виноград',
    'strawberry': 'Полуниця',
    'watermelon': 'Кавун',
    'lemon': 'Лимон',
    'pear': 'Груша',
    'peach': 'Персик',
    'oil': 'Олія',
    'olive oil': 'Олія оливкова',
    'sugar': 'Цукор',
    'flour': 'Борошно',
    'salt': 'Сіль',
    'honey': 'Мед',
    'walnut': 'Горіх волоський',
    'almond': 'Мигдаль',
    'peanut': 'Арахіс',
    'chocolate': 'Шоколад',
    'lentils': 'Сочевиця',
    'chickpeas': 'Нут',
    'beans': 'Квасоля',
    'peas': 'Горох',
    'tofu': 'Тофу',
    'avocado': 'Авокадо',
    'fish': 'Риба',
  };

  Future<List<FoodItemModel>> searchFoods(String query) async {
    final q = query.trim();
    if (q.length < 2) return [];

    final lower = q.toLowerCase();
    final searchQuery = _translations[lower] ?? query;

    debugPrint('USDA: original="$query" translated="$searchQuery"');

    try {
      final uri = Uri.parse(
        '$_baseUrl/foods/search'
        '?query=${Uri.encodeComponent(searchQuery)}'
        '&api_key=$_apiKey'
        '&pageSize=25'
        '&dataType=Foundation,SR%20Legacy,Survey%20(FNDDS)',
      );

      final response = await _client.get(
        uri,
        headers: {'User-Agent': 'ApriGoal/1.0'},
      ).timeout(const Duration(seconds: 15));

      debugPrint('USDA status: ${response.statusCode}');

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final foods = data['foods'] as List<dynamic>? ?? [];

      debugPrint('USDA foods count: ${foods.length}');

      final out = <FoodItemModel>[];
      for (final raw in foods) {
        if (raw is! Map) continue;
        try {
          final item = _parseFood(
            Map<String, dynamic>.from(raw.cast<String, dynamic>()),
          );
          if (item != null) out.add(item);
        } on Object {
          continue;
        }
      }
      return out;
    } catch (e, st) {
      debugPrint('USDA error: $e\n$st');
      return [];
    }
  }

  /// Локалізує опис USDA до української, якщо є відповідник у словнику.
  String _localizedDescription(String description, String brandOwner) {
    final raw = description.trim();
    final lower = raw.toLowerCase();

    String? hit(String key) => _toUkrainian[key];

    var label = hit(lower);
    if (label != null) {
      return brandOwner.isNotEmpty ? '$label ($brandOwner)' : label;
    }

    for (final chunk in lower.split(',').map((s) => s.trim())) {
      if (chunk.isEmpty) continue;
      final byChunk = hit(chunk);
      if (byChunk != null) {
        return brandOwner.isNotEmpty ? '$byChunk ($brandOwner)' : byChunk;
      }
      final firstToken = chunk.split(RegExp(r'\s+')).first;
      final byToken = hit(firstToken);
      if (byToken != null) {
        return brandOwner.isNotEmpty ? '$byToken ($brandOwner)' : byToken;
      }
    }

    var bestLen = 0;
    String? bestUk;
    for (final e in _toUkrainian.entries) {
      if (lower.contains(e.key) && e.key.length > bestLen) {
        bestLen = e.key.length;
        bestUk = e.value;
      }
    }
    if (bestUk != null) {
      return brandOwner.isNotEmpty ? '$bestUk ($brandOwner)' : bestUk;
    }

    final fallback =
        brandOwner.isNotEmpty ? '$raw ($brandOwner)' : raw;
    return fallback.isEmpty ? raw : fallback;
  }

  FoodItemModel? _parseFood(Map<String, dynamic> f) {
    try {
      final description = (f['description'] as String?)?.trim() ?? '';
      final brandOwner = (f['brandOwner'] as String?)?.trim() ?? '';
      final dataType = (f['dataType'] as String?)?.trim() ?? '';

      // Ігноруємо ресторанні / упаковані записи Branded — залишаємо reference-дані.
      if (dataType == 'Branded') return null;

      final displayName = _localizedDescription(description, brandOwner);
      if (displayName.trim().isEmpty) return null;

      final fdcRaw = f['fdcId'];
      final fdcId = fdcRaw?.toString();
      if (fdcId == null || fdcId.isEmpty) return null;

      final nutrients = f['foodNutrients'] as List<dynamic>? ?? [];

      double? getN(int id) {
        for (final n in nutrients) {
          if (n is! Map) continue;
          final m = Map<String, dynamic>.from(n.cast<String, dynamic>());
          int? nid;
          final rawId = m['nutrientId'];
          if (rawId is int) {
            nid = rawId;
          } else if (rawId is num) {
            nid = rawId.toInt();
          }
          final nutNested = m['nutrient'];
          if (nid == null && nutNested is Map) {
            final nm =
                Map<String, dynamic>.from(nutNested.cast<String, dynamic>());
            final idRaw = nm['id'];
            if (idRaw is int) {
              nid = idRaw;
            } else if (idRaw is num) {
              nid = idRaw.toInt();
            }
          }
          if (nid != id) continue;
          final v = m['value'] ?? m['amount'];
          if (v is num) return v.toDouble();
        }
        return null;
      }

      final kcal = getN(1008);
      final prot = getN(1003);
      final fat = getN(1004);
      final carbs = getN(1005);

      if (kcal == null || kcal <= 0) return null;

      return FoodItemModel(
        id: 'usda_$fdcId',
        name: displayName,
        brand: brandOwner.isEmpty ? null : brandOwner,
        imageUrl: null,
        servingSize: '100г',
        kcalPer100g: kcal,
        proteinPer100g: prot,
        fatPer100g: fat,
        carbsPer100g: carbs,
        source: 'usda',
      );
    } catch (e, st) {
      debugPrint('USDA parse error: $e\n$st');
      return null;
    }
  }
}
