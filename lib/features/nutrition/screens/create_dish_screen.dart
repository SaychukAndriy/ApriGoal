import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../l10n/l10n_ext.dart';
import '../../dashboard/bloc/dashboard_bloc.dart';
import '../../recipes/models/food_item_model.dart';
import '../models/dish_ingredient.dart';
import '../models/recipe_item.dart';
import '../repository/nutrition_repository.dart';
import 'food_search_screen.dart';

/// Необов’язкові параметри для пошуку інгредієнтів (прийом їжі / день журналу).
class CreateDishScreenArgs {
  const CreateDishScreenArgs({
    required this.mealType,
    required this.selectedDate,
  });

  final String mealType;
  final DateTime selectedDate;
}

class CreateDishScreen extends StatefulWidget {
  const CreateDishScreen({super.key, this.args});

  final CreateDishScreenArgs? args;

  @override
  State<CreateDishScreen> createState() => _CreateDishScreenState();
}

class _CreateDishScreenState extends State<CreateDishScreen> {
  late TextEditingController _nameController;
  late TextEditingController _weightController;
  late TextEditingController _servingsController;
  final _picker = ImagePicker();
  final _repo = NutritionRepository();

  final List<DishIngredient> _ingredients = [];
  XFile? _imageFile;
  bool _saving = false;

  String get _mealType =>
      widget.args?.mealType ?? _mealTypeFallback();
  DateTime get _selectedDate =>
      widget.args?.selectedDate ?? DateTime.now();

  static String _mealTypeFallback() {
    final h = DateTime.now().hour;
    if (h >= 6 && h < 10) return MealTypes.breakfast;
    if (h >= 10 && h < 12) return MealTypes.snack;
    if (h >= 12 && h < 15) return MealTypes.lunch;
    if (h >= 15 && h < 17) return MealTypes.snack2;
    if (h >= 17 && h < 21) return MealTypes.dinner;
    if (h >= 21 && h < 23) return MealTypes.snack3;
    return MealTypes.breakfast;
  }

  double get _totalKcal =>
      _ingredients.fold(0.0, (s, i) => s + i.kcal);
  double get _totalProt =>
      _ingredients.fold(0.0, (s, i) => s + i.prot);
  double get _totalFat =>
      _ingredients.fold(0.0, (s, i) => s + i.fat);
  double get _totalCarbs =>
      _ingredients.fold(0.0, (s, i) => s + i.carbs);

  double get _parsedWeightField =>
      double.tryParse(_weightController.text.trim().replaceAll(',', '.')) ??
      0;

  double get _ingredientWeightSum =>
      _ingredients.fold(0.0, (s, i) => s + i.grams);

  double get _totalWeight {
    final w = _parsedWeightField;
    if (w > 0) return w;
    return _ingredientWeightSum;
  }

  double get _kcalPer100g =>
      _totalWeight > 0 ? _totalKcal / _totalWeight * 100 : 0;
  double get _protPer100g =>
      _totalWeight > 0 ? _totalProt / _totalWeight * 100 : 0;
  double get _fatPer100g =>
      _totalWeight > 0 ? _totalFat / _totalWeight * 100 : 0;
  double get _carbsPer100g =>
      _totalWeight > 0 ? _totalCarbs / _totalWeight * 100 : 0;

  bool get _canSave =>
      _nameController.text.trim().isNotEmpty &&
      _ingredients.isNotEmpty &&
      (_totalWeight) > 0;

  void _refresh() => setState(() {});

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _weightController = TextEditingController(text: '300');
    _servingsController = TextEditingController(text: '1');
    _nameController.addListener(_refresh);
    _weightController.addListener(_refresh);
    _servingsController.addListener(_refresh);
  }

  @override
  void dispose() {
    _nameController.removeListener(_refresh);
    _weightController.removeListener(_refresh);
    _servingsController.removeListener(_refresh);
    _nameController.dispose();
    _weightController.dispose();
    _servingsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final x = await _picker.pickImage(source: ImageSource.gallery);
    if (!mounted) return;
    if (x != null) setState(() => _imageFile = x);
  }

  Future<void> _addIngredient() async {
    final food = await Navigator.of(context).push<FoodItemModel?>(
      MaterialPageRoute(
        builder: (_) => FoodSearchScreen(
          mode: FoodSearchMode.ingredient,
          mealType: _mealType,
          selectedDate: DateTime(
            _selectedDate.year,
            _selectedDate.month,
            _selectedDate.day,
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (food == null) return;

    final grams = await _showGramsDialog(food);

    if (!mounted) return;
    if (grams == null || grams <= 0) return;

    setState(() {
      _ingredients.add(DishIngredient(food: food, grams: grams));
    });
  }

  Future<double?> _showGramsDialog(FoodItemModel food) async {
    if (!mounted) return null;
    return showDialog<double>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      builder: (context) => _GramsInputDialog(titleText: food.name),
    );
  }

  Future<void> _save() async {
    if (!mounted) return;
    if (!_canSave) return;
    setState(() => _saving = true);
    try {
      final ingMaps = _ingredients
          .map(
            (i) => {
              'name': i.food.name,
              'grams': i.grams,
              'kcal': i.kcal,
              'prot': i.prot,
              'fat': i.fat,
              'carbs': i.carbs,
            },
          )
          .toList();

      await _repo.addCustomDishConstructor(
        name: _nameController.text.trim(),
        kcalPer100g: _kcalPer100g,
        proteinPer100g: _protPer100g,
        fatPer100g: _fatPer100g,
        carbsPer100g: _carbsPer100g,
        totalWeightG: _totalWeight,
        servings: int.tryParse(_servingsController.text.trim()) ?? 1,
        ingredients: ingMaps,
      );
      if (!mounted) return;
      final l10n = context.l10n;
      context.read<DashboardBloc>().add(DashboardLoadRequested(
            locale: Localizations.localeOf(context),
          ));
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.dishSaved),
            backgroundColor: const Color(0xFF2D5A27),
          ),
        );
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF8),
      appBar: AppBar(
        title: Text(l10n.createDishTitle),
        backgroundColor: const Color(0xFF2D5A27),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: (_canSave && !_saving) ? _save : null,
          ),
        ],
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.only(
          bottom: 32 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: double.infinity,
                height: 180,
                color: const Color(0xFF2D5A27).withValues(alpha: 0.1),
                child: _imageFile != null
                    ? Image.file(
                        File(_imageFile!.path),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: 180,
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_a_photo,
                            size: 48,
                            color: Color(0xFF2D5A27),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.addPhoto,
                            style: const TextStyle(color: Color(0xFF2D5A27)),
                          ),
                        ],
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: l10n.dishNameHint,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Color(0xFF2D5A27),
                          width: 2,
                        ),
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      SizedBox(
                        width: 100,
                        child: TextField(
                          controller: _weightController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '300',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Color(0xFF2D5A27),
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        l10n.totalDishWeight,
                        style: const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.ingredients,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _addIngredient,
                        icon:
                            const Icon(Icons.add, color: Color(0xFF2D5A27)),
                        label: Text(
                          l10n.add,
                          style: const TextStyle(color: Color(0xFF2D5A27)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_ingredients.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          l10n.addIngredientsHint,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ),
                    )
                  else
                    ..._ingredients.asMap().entries.map((entry) {
                      final i = entry.key;
                      final ing = entry.value;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    ing.food.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    l10n.ingredientLine(
                                      ing.grams.toStringAsFixed(0),
                                      ing.kcal.toStringAsFixed(0),
                                    ),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                                size: 20,
                              ),
                              onPressed: () => setState(() {
                                _ingredients.removeAt(i);
                              }),
                            ),
                          ],
                        ),
                      );
                    }),
                  const SizedBox(height: 24),
                  if (_ingredients.isNotEmpty) ...[
                    Text(
                      l10n.nutritionPer100g,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 2.5,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      children: [
                        _nutrCard(
                          '🔥',
                          l10n.calories,
                          l10n.kcalValue(
                            _kcalPer100g.toStringAsFixed(0),
                          ),
                        ),
                        _nutrCard(
                          '🥩',
                          l10n.protein,
                          '${_protPer100g.toStringAsFixed(1)} ${l10n.unitG}',
                        ),
                        _nutrCard(
                          '🧈',
                          l10n.fat,
                          '${_fatPer100g.toStringAsFixed(1)} ${l10n.unitG}',
                        ),
                        _nutrCard(
                          '🌾',
                          l10n.carbs,
                          '${_carbsPer100g.toStringAsFixed(1)} ${l10n.unitG}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                  Row(
                    children: [
                      Text(
                        l10n.servingsCount,
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 80,
                        child: TextField(
                          controller: _servingsController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(l10n.servingsShort),
                    ],
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _canSave
                            ? const Color(0xFF2D5A27)
                            : Colors.grey.shade300,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: (_canSave && !_saving) ? _save : null,
                      child: Text(
                        l10n.saveDish,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nutrCard(String emoji, String label, String value) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$emoji $label',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D5A27),
            ),
          ),
        ],
      ),
    );
  }
}

/// Контролер поля «грами» належить цьому State і dispose після закриття діалогу.
class _GramsInputDialog extends StatefulWidget {
  const _GramsInputDialog({required this.titleText});

  final String titleText;

  @override
  State<_GramsInputDialog> createState() => _GramsInputDialogState();
}

class _GramsInputDialogState extends State<_GramsInputDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '100');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Text(
        widget.titleText,
        style: const TextStyle(fontSize: 16),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.howManyGrams,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              autofocus: true,
              decoration: InputDecoration(
                suffixText: l10n.unitG,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF2D5A27),
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            l10n.cancel,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2D5A27),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () {
            final text = _controller.text.trim().replaceAll(',', '.');
            final grams = double.tryParse(text);
            Navigator.of(context).pop(grams);
          },
          child: Text(l10n.add),
        ),
      ],
    );
  }
}
