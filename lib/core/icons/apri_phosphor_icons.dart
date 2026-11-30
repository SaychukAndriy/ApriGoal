import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../features/nutrition/models/recipe_item.dart';

IconData apriMealSlotIcon(String slotId) {
  return switch (slotId) {
    MealTypes.breakfast => PhosphorIconsLight.coffee,
    MealTypes.lunch => PhosphorIconsLight.forkKnife,
    MealTypes.dinner => PhosphorIconsLight.moon,
    MealTypes.snack => PhosphorIconsLight.orangeSlice,
    MealTypes.snack2 || MealTypes.snack3 => PhosphorIconsLight.cookie,
    _ => PhosphorIconsLight.forkKnife,
  };
}
