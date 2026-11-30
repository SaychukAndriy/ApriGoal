/// Візуальна картка дії Apri в чаті (запис їжі, уточнення грамів, створена страва).
class ApriActionCard {
  const ApriActionCard({
    required this.kind,
    this.foodName,
    this.mealLabel,
    this.grams,
    this.calories,
    this.protein,
    this.fat,
    this.carbs,
    this.dishName,
  });

  static const addFood = 'add_food';
  static const askGrams = 'ask_grams';
  static const createDish = 'create_dish';

  final String kind;
  final String? foodName;
  final String? mealLabel;
  final double? grams;
  final double? calories;
  final double? protein;
  final double? fat;
  final double? carbs;
  final String? dishName;

  bool get triggersDashboardRefresh =>
      kind == addFood || kind == createDish;
}
