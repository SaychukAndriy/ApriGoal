import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../../../l10n/meal_l10n.dart';

class RecipeItem {
  const RecipeItem({
    required this.id,
    required this.name,
    required this.calories,
    required this.proteins,
    required this.fats,
    required this.carbs,
    required this.ingredients,
    required this.steps,
    required this.placeholderColor,
  });

  final String id;
  final String name;
  final int calories;
  final int proteins;
  final int fats;
  final int carbs;
  final List<String> ingredients;
  final List<String> steps;
  final Color placeholderColor;
}

const List<RecipeItem> kSampleRecipes = [
  RecipeItem(
    id: 'r_oat',
    name: 'Вівсянка з ягодами',
    calories: 320,
    proteins: 12,
    fats: 8,
    carbs: 52,
    ingredients: [
      'Вівсяні пластівки 60 г',
      'Молоко 200 мл',
      'Ягоди 80 г',
      'Мед 1 ч. л.',
    ],
    steps: [
      'Зваріть пластівки на молоці 7 хв.',
      'Додайте ягоди та мед.',
    ],
    placeholderColor: Color(0xFF8D6E63),
  ),
  RecipeItem(
    id: 'r_chicken',
    name: 'Куряча грудка з булгуром',
    calories: 480,
    proteins: 45,
    fats: 12,
    carbs: 48,
    ingredients: [
      'Куряча грудка 180 г',
      'Булгур 70 г',
      'Овочі гриль 150 г',
      'Оливкова олія 1 ст. л.',
    ],
    steps: [
      'Відваріть булгур.',
      'Обсмажте курку до готовності.',
      'Подавайте з овочами.',
    ],
    placeholderColor: Color(0xFFD4A574),
  ),
  RecipeItem(
    id: 'r_soup',
    name: 'Овочевий суп з бобовими',
    calories: 220,
    proteins: 12,
    fats: 6,
    carbs: 32,
    ingredients: [
      'Консервовані боби 100 г',
      'Морква, селера 200 г',
      'Бульйон 400 мл',
      'Часник 2 зубч.',
    ],
    steps: [
      'Підсмажте овочі 5 хв.',
      'Влийте бульйон і варіть 15 хв.',
      'Додайте боби, прогрійте.',
    ],
    placeholderColor: Color(0xFF81C784),
  ),
  RecipeItem(
    id: 'r_salmon',
    name: 'Лосось з кіноа',
    calories: 520,
    proteins: 38,
    fats: 22,
    carbs: 40,
    ingredients: [
      'Філе лосося 150 г',
      'Кіноа 60 г',
      'Шпинат 100 г',
      'Лимон',
    ],
    steps: [
      'Відваріть кіноа.',
      'Запечіть лосось 12 хв при 200°C.',
      'Змішайте зі шпинатом.',
    ],
    placeholderColor: Color(0xFFE57373),
  ),
  RecipeItem(
    id: 'r_pancake',
    name: 'Гречані млинці',
    calories: 280,
    proteins: 14,
    fats: 8,
    carbs: 38,
    ingredients: [
      'Гречане борошно 80 г',
      'Яйце 1 шт.',
      'Йогурт 100 г',
    ],
    steps: [
      'Змішайте інгредієнти в однорідне тісто.',
      'Випікайте на сковорідці з двох боків.',
    ],
    placeholderColor: Color(0xFFBCAAA4),
  ),
  RecipeItem(
    id: 'r_greek',
    name: 'Грецький салат',
    calories: 260,
    proteins: 10,
    fats: 18,
    carbs: 14,
    ingredients: [
      'Помідори, огірок 250 г',
      'Фета 60 г',
      'Оливки 30 г',
      'Оливкова олія',
    ],
    steps: [
      'Наріжте овочі кубиками.',
      'Додайте фету й оливки, полийте олією.',
    ],
    placeholderColor: Color(0xFFFFF59D),
  ),
  RecipeItem(
    id: 'r_tuna',
    name: 'Тост з тунцем',
    calories: 340,
    proteins: 28,
    fats: 12,
    carbs: 28,
    ingredients: [
      'Цільнозерновий хліб 2 скибки',
      'Консервований тунець 100 г',
      'Авокадо ½ шт.',
    ],
    steps: [
      'Підсушіть хліб.',
      'Змішайте тунець і авокадо, намазуйте.',
    ],
    placeholderColor: Color(0xFF90CAF9),
  ),
  RecipeItem(
    id: 'r_curry',
    name: 'Курка карі з рисом',
    calories: 560,
    proteins: 40,
    fats: 16,
    carbs: 68,
    ingredients: [
      'Курка 200 г',
      'Рис басматі 70 г',
      'Карі-паста 2 ч. л.',
      'Кокосове молоко 100 мл',
    ],
    steps: [
      'Відваріть рис.',
      'Тушкуйте курку з пастою, додайте кокосове молоко.',
      'Томіть 15 хв.',
    ],
    placeholderColor: Color(0xFFFFB74D),
  ),
  RecipeItem(
    id: 'r_cottage',
    name: 'Сир з горіхами та фруктом',
    calories: 240,
    proteins: 22,
    fats: 10,
    carbs: 18,
    ingredients: [
      'Сир 5% 200 г',
      'Горіхи 15 г',
      'Яблуко або банан 1 шт.',
    ],
    steps: [
      'Додайте подрібнені горіхи до сиру.',
      'Подавайте з нарізаним фруктом.',
    ],
    placeholderColor: Color(0xFFF48FB1),
  ),
  RecipeItem(
    id: 'r_shake',
    name: 'Протеїновий смузі',
    calories: 300,
    proteins: 28,
    fats: 8,
    carbs: 30,
    ingredients: [
      'Молоко 250 мл',
      'Банан 1 шт.',
      'Протеїн 1 мірна ложка',
    ],
    steps: [
      'Збийте в блендері до кремової текстури.',
    ],
    placeholderColor: Color(0xFFA5D6A7),
  ),
];

/// Localized display name for built-in sample recipes.
String localizedRecipeName(AppLocalizations l, RecipeItem r) {
  return switch (r.id) {
    'r_oat' => l.recipesCatalogOatmealBerries,
    'r_chicken' => l.recipesCatalogChickenBulgur,
    'r_salmon' => l.recipesCatalogBakedSalmon,
    _ => r.name,
  };
}

RecipeItem? recipeById(String id) {
  try {
    return kSampleRecipes.firstWhere((e) => e.id == id);
  } catch (_) {
    return null;
  }
}

abstract final class MealTypes {
  static const breakfast = 'breakfast';
  static const snack = 'snack';
  static const lunch = 'lunch';
  static const snack2 = 'snack2';
  static const dinner = 'dinner';
  static const snack3 = 'snack3';

  static const List<String> ordered = [
    breakfast,
    snack,
    lunch,
    snack2,
    dinner,
  ];

  static String label(AppLocalizations l, String t) => l.mealLabel(t);

  @Deprecated('Use MealTypes.label(l10n, t) instead')
  static String labelUk(String t) =>
      label(l10nFor(const Locale('uk')), t);
}
