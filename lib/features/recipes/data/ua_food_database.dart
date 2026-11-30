part 'ua_food_database_catalog.part.dart';
part 'ua_food_database_extras.part.dart';

/// Локальна українська база харчової цінності (на 100 г: ккал, білки, жири, вуглеводи).
///
/// Розширений блок генерується скриптом [tool/gen_ua_foods_extra.py].
class UaFoodEntry {
  final String name;
  final double kcal;
  final double prot;
  final double fat;
  final double carbs;
  final String category;
  final String emoji;

  const UaFoodEntry(
    this.name,
    this.kcal,
    this.prot,
    this.fat,
    this.carbs,
    this.category,
    this.emoji,
  );
}

/// Усі записи: основний довідник + додаткові позиції.
const kUaFoods = <UaFoodEntry>[
  ...kUaFoodCatalogCore,
  ...kUaFoodGeneratedExtras,
];
