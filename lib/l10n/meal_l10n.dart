import 'app_localizations.dart';
import '../features/nutrition/models/recipe_item.dart';

extension MealTypesL10n on AppLocalizations {
  String mealLabel(String mealType) {
    return switch (mealType) {
      MealTypes.breakfast => mealBreakfast,
      MealTypes.snack => mealSnack,
      MealTypes.lunch => mealLunch,
      MealTypes.snack2 => mealSnack2,
      MealTypes.dinner => mealDinner,
      MealTypes.snack3 => mealSnack3,
      _ => mealType,
    };
  }
}
