import '../../../l10n/app_localizations.dart';

/// Модель продукту / страви для пошуку та детального екрана.
class FoodItemModel {
  const FoodItemModel({
    required this.id,
    required this.name,
    this.brand,
    this.imageUrl,
    this.servingSize,
    this.kcalPer100g,
    this.proteinPer100g,
    this.fatPer100g,
    this.carbsPer100g,
    this.kcalPerPortion,
    this.proteinPerPortion,
    this.fatPerPortion,
    this.carbsPerPortion,
    required this.source,
    this.emoji,
  });

  /// Для Open Food Facts — штрихкод товару; для інших джерел — стабільний строковий id.
  final String id;
  final String name;
  final String? brand;
  final String? imageUrl;
  final String? servingSize;
  final double? kcalPer100g;
  final double? proteinPer100g;
  final double? fatPer100g;
  final double? carbsPer100g;
  final int? kcalPerPortion;
  final int? proteinPerPortion;
  final int? fatPerPortion;
  final int? carbsPerPortion;

  /// Для рядка пошуку з локальної БД — емодзі-категорія.
  final String? emoji;

  /// `spoonacular` | `usda` | `custom` | `recipe` | `local`
  final String source;

  String subtitle(AppLocalizations l) {
    if (source == 'recipe' && kcalPerPortion != null) {
      return l.kcalPerServing('$kcalPerPortion');
    }
    if (source == 'local' && kcalPer100g != null) {
      return l.kcalPer100gLocal('${kcalPer100g!.round()}');
    }
    if (source == 'manual' && kcalPer100g != null) {
      return l.kcalPer100gManual('${kcalPer100g!.round()}');
    }
    if (kcalPer100g != null) {
      return l.kcalPer100g('${kcalPer100g!.round()}');
    }
    return l.noCalorieData;
  }

  Map<String, dynamic> toFirestoreMap() => {
        'id': id,
        'name': name,
        'brand': brand,
        'imageUrl': imageUrl,
        'servingSize': servingSize,
        'kcalPer100g': kcalPer100g,
        'proteinPer100g': proteinPer100g,
        'fatPer100g': fatPer100g,
        'carbsPer100g': carbsPer100g,
        'kcalPerPortion': kcalPerPortion,
        'proteinPerPortion': proteinPerPortion,
        'fatPerPortion': fatPerPortion,
        'carbsPerPortion': carbsPerPortion,
        'source': source,
        if (emoji != null) 'emoji': emoji,
      };

  factory FoodItemModel.fromFirestoreMap(Map<String, dynamic> m) {
    return FoodItemModel(
      id: m['id'] as String? ?? '',
      name: m['name'] as String? ?? '',
      brand: m['brand'] as String?,
      imageUrl: m['imageUrl'] as String?,
      servingSize: m['servingSize'] as String?,
      kcalPer100g: (m['kcalPer100g'] as num?)?.toDouble(),
      proteinPer100g: (m['proteinPer100g'] as num?)?.toDouble(),
      fatPer100g: (m['fatPer100g'] as num?)?.toDouble(),
      carbsPer100g: (m['carbsPer100g'] as num?)?.toDouble(),
      kcalPerPortion: (m['kcalPerPortion'] as num?)?.round(),
      proteinPerPortion: (m['proteinPerPortion'] as num?)?.round(),
      fatPerPortion: (m['fatPerPortion'] as num?)?.round(),
      carbsPerPortion: (m['carbsPerPortion'] as num?)?.round(),
      source: m['source'] as String? ?? 'custom',
      emoji: m['emoji'] as String?,
    );
  }

  factory FoodItemModel.fromMealEntry({
    required String foodName,
    required Map<String, dynamic> e,
  }) {
    final cals = (e['calories'] as num?)?.toDouble() ?? 0;
    final grams = (e['grams'] as num?)?.toDouble();
    final p = (e['proteins'] as num?)?.toDouble() ?? 0;
    final f = (e['fats'] as num?)?.toDouble() ?? 0;
    final cb = (e['carbs'] as num?)?.toDouble() ?? 0;
    final g = grams != null && grams > 0 ? grams : 100.0;
    final k100 = (cals / g) * 100;
    final p100 = (p / g) * 100;
    final f100 = (f / g) * 100;
    final c100 = (cb / g) * 100;
    final safeId =
        'custom_${foodName.hashCode.abs()}_${cals.round()}'.replaceAll('/', '_');
    return FoodItemModel(
      id: safeId,
      name: foodName,
      brand: null,
      imageUrl: null,
      servingSize: grams != null ? '${grams.round()} г' : null,
      kcalPer100g: k100,
      proteinPer100g: p100,
      fatPer100g: f100,
      carbsPer100g: c100,
      source: 'custom',
      emoji: null,
    );
  }

  /// Документ `users/{uid}/customDishes/{docId}` (ручний запис та сумісні поля).
  factory FoodItemModel.fromCustomDishDoc(String docId, Map<String, dynamic> m) {
    return FoodItemModel(
      id: 'customDish_$docId',
      name: (m['name'] as String?)?.trim() ?? '',
      brand: null,
      imageUrl: m['imageUrl'] as String?,
      servingSize: null,
      kcalPer100g: (m['kcalPer100g'] as num?)?.toDouble(),
      proteinPer100g: (m['proteinPer100g'] as num?)?.toDouble(),
      fatPer100g: (m['fatPer100g'] as num?)?.toDouble(),
      carbsPer100g: (m['carbsPer100g'] as num?)?.toDouble(),
      source: m['source'] as String? ?? 'manual',
      emoji: null,
    );
  }

  factory FoodItemModel.fromRecipeItem({
    required String id,
    required String name,
    required int calories,
    required int proteins,
    required int fats,
    required int carbs,
  }) {
    const refG = 250.0;
    return FoodItemModel(
      id: id,
      name: name,
      brand: 'ApriGoal recipe',
      imageUrl: null,
      servingSize: '1 serving',
      kcalPer100g: calories * 100 / refG,
      proteinPer100g: proteins * 100 / refG,
      fatPer100g: fats * 100 / refG,
      carbsPer100g: carbs * 100 / refG,
      kcalPerPortion: calories,
      proteinPerPortion: proteins,
      fatPerPortion: fats,
      carbsPerPortion: carbs,
      source: 'recipe',
      emoji: null,
    );
  }

  FoodItemModel copyWith({
    String? id,
    String? name,
    String? brand,
    String? imageUrl,
    String? servingSize,
    double? kcalPer100g,
    double? proteinPer100g,
    double? fatPer100g,
    double? carbsPer100g,
    int? kcalPerPortion,
    int? proteinPerPortion,
    int? fatPerPortion,
    int? carbsPerPortion,
    String? source,
    String? emoji,
  }) {
    return FoodItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      imageUrl: imageUrl ?? this.imageUrl,
      servingSize: servingSize ?? this.servingSize,
      kcalPer100g: kcalPer100g ?? this.kcalPer100g,
      proteinPer100g: proteinPer100g ?? this.proteinPer100g,
      fatPer100g: fatPer100g ?? this.fatPer100g,
      carbsPer100g: carbsPer100g ?? this.carbsPer100g,
      kcalPerPortion: kcalPerPortion ?? this.kcalPerPortion,
      proteinPerPortion: proteinPerPortion ?? this.proteinPerPortion,
      fatPerPortion: fatPerPortion ?? this.fatPerPortion,
      carbsPerPortion: carbsPerPortion ?? this.carbsPerPortion,
      source: source ?? this.source,
      emoji: emoji ?? this.emoji,
    );
  }
}
