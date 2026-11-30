import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme.dart';
import '../../../l10n/l10n_ext.dart';
import '../../recipes/repository/favourite_foods_repository.dart';
import '../../recipes/services/combined_food_service.dart';
import '../../recipes/services/local_food_service.dart';
import '../../recipes/services/open_food_facts_service.dart';
import '../bloc/dashboard_food_search_cubit.dart';
import '../models/recipe_item.dart';
import '../repository/nutrition_repository.dart';
import '../widgets/dashboard_food_search_sheet.dart';

/// Режим екрану пошуку їжі.
enum FoodSearchMode {
  /// Вибір продукту для інгредієнта (повертається через [Navigator.pop]).
  ingredient,
}

/// Повноекранний пошук продуктів (інгредієнт без запису в щоденник).
class FoodSearchScreen extends StatelessWidget {
  const FoodSearchScreen({
    super.key,
    required this.mode,
    this.mealType,
    this.selectedDate,
  });

  final FoodSearchMode mode;
  final String? mealType;
  final DateTime? selectedDate;

  static String _mealFallback() {
    final h = DateTime.now().hour;
    if (h >= 6 && h < 10) return MealTypes.breakfast;
    if (h >= 10 && h < 12) return MealTypes.snack;
    if (h >= 12 && h < 15) return MealTypes.lunch;
    if (h >= 15 && h < 17) return MealTypes.snack2;
    if (h >= 17 && h < 21) return MealTypes.dinner;
    if (h >= 21 && h < 23) return MealTypes.snack3;
    return MealTypes.breakfast;
  }

  @override
  Widget build(BuildContext context) {
    final mt = mealType ?? _mealFallback();
    final sd = selectedDate ?? DateTime.now();
    final day = DateTime(sd.year, sd.month, sd.day);

    final pickIngredient = mode == FoodSearchMode.ingredient;
    final l10n = context.l10n;

    return BlocProvider(
      create: (_) {
        final c = DashboardFoodSearchCubit(
          selectedDate: day,
          combinedFood: CombinedFoodService(
            LocalFoodService(),
            OpenFoodFactsService(),
          ),
          nutritionRepository: NutritionRepository(),
          favouritesRepository: FavouriteFoodsRepository(),
        );
        Future.microtask(() => c.bootstrap());
        return c;
      },
      child: Scaffold(
        backgroundColor: ApriGoalColors.surface,
        appBar: AppBar(
          title: Text(
            pickIngredient ? l10n.pickIngredientTitle : l10n.searchTitle,
          ),
        ),
        body: DashboardFoodSearchPanel(
          mealType: mt,
          selectedDate: day,
          pickIngredientMode: pickIngredient,
          fullPage: true,
        ),
      ),
    );
  }
}
