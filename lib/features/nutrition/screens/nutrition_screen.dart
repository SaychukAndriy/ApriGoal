import 'package:flutter/material.dart';

import '../../recipes/screens/recipes_screen.dart';

/// Екран розділу «Харчування» у нижній навігації — той самий вміст, що й [RecipesScreen].
///
/// Швидке додавання страв до прийому їжі виконується з головної (модальний аркуш пошуку).
class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context) => const RecipesScreen();
}
