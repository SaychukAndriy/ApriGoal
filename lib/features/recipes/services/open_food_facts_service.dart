import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/food_item_model.dart';

/// Пошук продуктів через Open Food Facts (без денного ліміту).
class OpenFoodFactsService {
  OpenFoodFactsService({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl = 'https://world.openfoodfacts.org';

  final http.Client _client;

  /// Зворісна сумісність.
  Future<List<FoodItemModel>> searchProducts(String query) async =>
      searchFoods(query);

  /// Пошук продукту за штрихкодом (Open Food Facts API v2).
  Future<FoodItemModel?> lookupBarcode(String barcode) async {
    final trimmed = barcode.trim();
    if (trimmed.isEmpty) return null;

    try {
      final uri = Uri.parse(
        '$_baseUrl/api/v2/product/$trimmed'
        '?fields=code,product_name,product_name_uk,'
        'nutriments,image_front_small_url,brands,serving_size',
      );

      final response = await _client
          .get(
            uri,
            headers: {
              'User-Agent': 'ApriGoal/1.0 (Flutter)',
            },
          )
          .timeout(const Duration(seconds: 10));

      debugPrint('Barcode lookup status: ${response.statusCode}');
      debugPrint('Barcode: $trimmed');

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      debugPrint('Barcode API status field: ${data['status']}');

      if (data['status'] != 1) return null;

      final product = data['product'] as Map<String, dynamic>?;
      if (product == null) return null;

      final merged = Map<String, dynamic>.from(product);
      merged['code'] = trimmed;

      final parsed = _parseProduct(merged);
      return parsed?.item;
    } catch (e, st) {
      debugPrint('Barcode error: $e\n$st');
      return null;
    }
  }

  Future<List<FoodItemModel>> searchFoods(String query) async {
    final q = query.trim();
    if (q.length < 2) return [];

    try {
      final uri = Uri.parse(
        '$_baseUrl/cgi/search.pl'
        '?search_terms=${Uri.encodeComponent(q)}'
        '&search_simple=1'
        '&action=process'
        '&json=1'
        '&page_size=25'
        '&lc=uk,en'
        '&fields=code,product_name,product_name_uk,'
        'nutriments,image_front_small_url,serving_size,brands',
      );

      debugPrint('OFF URL: $uri');

      final response = await _client
          .get(
            uri,
            headers: {
              'User-Agent':
                  'ApriGoal/1.0 (Flutter; contact@aprigoal.com)',
            },
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('OFF status: ${response.statusCode}');
      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final products = data['products'] as List<dynamic>? ?? [];
      debugPrint('OFF products: ${products.length}');

      final parsed = <_OffParsed>[];
      for (final raw in products) {
        if (raw is! Map) continue;
        try {
          final row = _parseProduct(
            Map<String, dynamic>.from(raw.cast<String, dynamic>()),
          );
          if (row != null) parsed.add(row);
        } on Object {
          continue;
        }
      }

      parsed.sort((a, b) {
        final aUk = a.usedUkTitle ? 0 : 1;
        final bUk = b.usedUkTitle ? 0 : 1;
        if (aUk != bUk) return aUk.compareTo(bUk);

        final aBrandNoise = a.brandAppendedToDisplay ? 1 : 0;
        final bBrandNoise = b.brandAppendedToDisplay ? 1 : 0;
        if (aBrandNoise != bBrandNoise) {
          return aBrandNoise.compareTo(bBrandNoise);
        }

        return 0;
      });

      return parsed.map((e) => e.item).toList();
    } catch (e, st) {
      debugPrint('OFF error: $e\n$st');
      return [];
    }
  }

  bool _isUkrainianOrLatin(String text) {
    if (text.isEmpty) return false;
    final russianOnly = RegExp('[ыэъё]');
    return !russianOnly.hasMatch(text.toLowerCase());
  }

  bool _allowsVeryHighKcal(String titleLower) {
    return titleLower.contains('oil') ||
        titleLower.contains('олі') ||
        titleLower.contains('оливков') ||
        titleLower.contains('соняшник') ||
        titleLower.contains('рафін') ||
        titleLower.contains('ghee') ||
        titleLower.contains('ланолін');
  }

  _OffParsed? _parseProduct(Map<String, dynamic> p) {
    try {
      final usedUkTitle =
          ((p['product_name_uk'] as String?)?.trim().isNotEmpty ?? false);

      String? name = (p['product_name_uk'] as String?)?.trim();
      if (name == null || name.isEmpty) {
        final generic = (p['product_name'] as String?)?.trim() ?? '';
        if (_isUkrainianOrLatin(generic)) {
          name = generic;
        }
      }

      if (name == null || name.isEmpty) return null;
      if (name.length < 2) return null;

      final nutRaw = p['nutriments'];
      if (nutRaw is! Map) return null;
      final n = Map<String, dynamic>.from(nutRaw.cast<String, dynamic>());

      double? getN(String baseKey) {
        final val = n[baseKey] ?? n['${baseKey}_100g'];
        return (val as num?)?.toDouble();
      }

      double? kcal = getN('energy-kcal') ??
          getN('energy_kcal') ??
          _kcalFromKj(n);

      if (kcal == null || kcal <= 0) return null;

      final titleLower = name.toLowerCase();
      if (kcal > 900 && !_allowsVeryHighKcal(titleLower)) return null;

      final prot = getN('proteins');
      final fat = getN('fat');
      final carbs = getN('carbohydrates');

      final brandRaw = (p['brands'] as String?)?.trim() ?? '';
      final cleanBrand =
          brandRaw.split(',').map((s) => s.trim()).firstWhere(
                (s) => s.isNotEmpty,
                orElse: () => '',
              );

      var brandAppendedToDisplay = false;
      String displayName = name;
      final brandForModel = cleanBrand.isNotEmpty && cleanBrand.length <= 20
          ? cleanBrand
          : null;

      if (brandForModel != null &&
          !titleLower.contains(brandForModel.toLowerCase())) {
        displayName = '$name ($brandForModel)';
        brandAppendedToDisplay = true;
      }

      final rawUrl = p['image_front_small_url'] as String?;
      final imageUrl =
          rawUrl != null && rawUrl.trim().isNotEmpty ? rawUrl.trim() : null;

      final codeRaw = p['code'];
      final code = codeRaw?.toString();
      final id = (code != null && code.isNotEmpty)
          ? 'off_$code'
          : 'off_${name.hashCode.abs()}';

      return _OffParsed(
        FoodItemModel(
          id: id,
          name: displayName,
          brand: brandForModel,
          imageUrl: imageUrl,
          servingSize:
              (p['serving_size'] as String?)?.trim().isNotEmpty == true
                  ? (p['serving_size'] as String).trim()
                  : '100г',
          kcalPer100g: kcal,
          proteinPer100g: prot,
          fatPer100g: fat,
          carbsPer100g: carbs,
          source: 'openfoodfacts',
        ),
        usedUkTitle: usedUkTitle,
        brandAppendedToDisplay: brandAppendedToDisplay,
      );
    } catch (e, st) {
      debugPrint('OFF parse error: $e\n$st');
      return null;
    }
  }

  double? _kcalFromKj(Map<String, dynamic> n) {
    final kj = (n['energy-kj_100g'] ?? n['energy_100g'] ?? n['energy-kj'])
        as num?;
    if (kj == null) return null;
    return kj.toDouble() / 4.184;
  }
}

class _OffParsed {
  _OffParsed(
    this.item, {
    required this.usedUkTitle,
    required this.brandAppendedToDisplay,
  });

  final FoodItemModel item;
  final bool usedUkTitle;
  final bool brandAppendedToDisplay;
}
