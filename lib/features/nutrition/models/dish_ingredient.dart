import '../../recipes/models/food_item_model.dart';

/// Інгредієнт у конструкторі власної страви.
class DishIngredient {
  DishIngredient({required this.food, required this.grams});

  final FoodItemModel food;
  double grams;

  double get kcal => (food.kcalPer100g ?? 0) * grams / 100;

  double get prot => (food.proteinPer100g ?? 0) * grams / 100;

  double get fat => (food.fatPer100g ?? 0) * grams / 100;

  double get carbs => (food.carbsPer100g ?? 0) * grams / 100;
}
