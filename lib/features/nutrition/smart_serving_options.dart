import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../recipes/models/food_item_model.dart';

/// Варіант порції для екрана продукту та швидкого додавання.
class ServingOption {
  const ServingOption({
    required this.label,
    required this.presetAmount,
    this.isRecipePortion = false,
  });

  final String label;
  final double presetAmount;

  /// Якщо true — кількість трактується як кількість порцій рецепту (макроси з порції).
  final bool isRecipePortion;
}

/// Розумні пресети порцій за назвою продукту (українські ключові слова).
List<ServingOption> servingOptionsForFood(
  FoodItemModel food,
  Locale locale,
) {
  final l10n = l10nFor(locale);
  final name = food.name.toLowerCase();

  List<ServingOption> core;

  if (name.contains('яйц') || name.contains('яєц')) {
    core = [
      ServingOption(label: l10n.servingUnitG, presetAmount: 100),
      ServingOption(label: l10n.servingEggPiece55, presetAmount: 55),
      ServingOption(label: l10n.servingEggLarge70, presetAmount: 70),
      ServingOption(label: l10n.serving100g, presetAmount: 100),
    ];
  } else if (name.contains('яблук') ||
      name.contains('груш') ||
      name.contains('персик') ||
      name.contains('апельсин') ||
      name.contains('мандарин') ||
      name.contains('банан')) {
    core = [
      ServingOption(label: l10n.servingUnitG, presetAmount: 100),
      ServingOption(label: l10n.servingPiece150, presetAmount: 150),
      ServingOption(label: l10n.serving100g, presetAmount: 100),
      ServingOption(label: l10n.serving200g, presetAmount: 200),
      ServingOption(label: l10n.serving50g, presetAmount: 50),
    ];
  } else if (name.contains('сир') || name.contains('масло')) {
    core = [
      ServingOption(label: l10n.servingUnitG, presetAmount: 100),
      ServingOption(label: l10n.servingSlice20, presetAmount: 20),
      ServingOption(label: l10n.serving5g, presetAmount: 5),
      ServingOption(label: l10n.servingPortion50, presetAmount: 50),
      ServingOption(label: l10n.serving100g, presetAmount: 100),
    ];
  } else if (name.contains('хліб') ||
      name.contains('батон') ||
      name.contains('булк') ||
      name.contains('тост')) {
    core = [
      ServingOption(label: l10n.servingUnitG, presetAmount: 100),
      ServingOption(label: l10n.servingSlice30, presetAmount: 30),
      ServingOption(label: l10n.servingSlice50, presetAmount: 50),
      ServingOption(label: l10n.serving100g, presetAmount: 100),
    ];
  } else if (name.contains('курк') ||
      name.contains('філе') ||
      name.contains('яловичин') ||
      name.contains('свинин') ||
      name.contains('лосос') ||
      name.contains('риб') ||
      name.contains('тунец') ||
      name.contains('тунець') ||
      name.contains('грудк')) {
    core = [
      ServingOption(label: l10n.servingUnitG, presetAmount: 100),
      ServingOption(label: l10n.servingPortion100, presetAmount: 100),
      ServingOption(label: l10n.servingPortion150, presetAmount: 150),
      ServingOption(label: l10n.serving200g, presetAmount: 200),
      ServingOption(label: l10n.serving50g, presetAmount: 50),
    ];
  } else if (name.contains('молок') ||
      name.contains('кефір') ||
      name.contains('йогурт') ||
      name.contains('сметан') ||
      name.contains('вершк')) {
    core = [
      ServingOption(label: l10n.servingUnitMl, presetAmount: 100),
      ServingOption(label: l10n.servingGlass200, presetAmount: 200),
      ServingOption(label: l10n.serving100ml, presetAmount: 100),
      ServingOption(label: l10n.serving250ml, presetAmount: 250),
      ServingOption(label: l10n.serving50ml, presetAmount: 50),
    ];
  } else if (name.contains('каш') ||
      name.contains('рис') ||
      name.contains('гречк') ||
      name.contains('вівсян') ||
      name.contains('макарон') ||
      name.contains('спагет')) {
    core = [
      ServingOption(label: l10n.servingUnitG, presetAmount: 100),
      ServingOption(label: l10n.servingPortion200, presetAmount: 200),
      ServingOption(label: l10n.serving100g, presetAmount: 100),
      ServingOption(label: l10n.serving150g, presetAmount: 150),
      ServingOption(label: l10n.serving250g, presetAmount: 250),
    ];
  } else if (name.contains('горіх') ||
      name.contains('мигдал') ||
      name.contains('арахіс') ||
      name.contains('насін')) {
    core = [
      ServingOption(label: l10n.servingUnitG, presetAmount: 100),
      ServingOption(label: l10n.servingHandful30, presetAmount: 30),
      ServingOption(label: l10n.serving10g, presetAmount: 10),
      ServingOption(label: l10n.serving50g, presetAmount: 50),
      ServingOption(label: l10n.serving100g, presetAmount: 100),
    ];
  } else {
    core = [
      ServingOption(label: l10n.servingUnitG, presetAmount: 100),
      ServingOption(label: l10n.serving100g, presetAmount: 100),
      ServingOption(label: l10n.serving50g, presetAmount: 50),
      ServingOption(label: l10n.serving150g, presetAmount: 150),
      ServingOption(label: l10n.servingPortion200, presetAmount: 200),
    ];
  }

  if (food.source == 'recipe' && food.kcalPerPortion != null) {
    return [
      ServingOption(
        label: l10n.servingRecipePortion,
        presetAmount: 1,
        isRecipePortion: true,
      ),
      ...core,
    ];
  }

  return core;
}
