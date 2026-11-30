import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dashboard/bloc/dashboard_bloc.dart';
import '../../nutrition/models/recipe_item.dart';
import '../../nutrition/repository/nutrition_repository.dart';
import '../../nutrition/screens/food_search_screen.dart';
import '../../nutrition/smart_serving_options.dart';
import '../models/food_item_model.dart';
import '../repository/favourite_foods_repository.dart';
import '../services/local_food_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../../../l10n/meal_l10n.dart';

/// Екстра для GoRouter: продукт + початковий прийом їжі (з головної).
class FoodDetailScreenExtra {
  const FoodDetailScreenExtra({
    required this.food,
    this.initialMealType,
  });

  final FoodItemModel food;
  final String? initialMealType;
}

const _bg = Color(0xFFFAFAF8);
const _primary = Color(0xFF2D5A27);
const _accentOrange = Color(0xFFC8541A);

String _mealTypeForNow() {
  final h = DateTime.now().hour;
  if (h >= 6 && h < 10) return MealTypes.breakfast;
  if (h >= 10 && h < 12) return MealTypes.snack;
  if (h >= 12 && h < 15) return MealTypes.lunch;
  if (h >= 15 && h < 17) return MealTypes.snack2;
  if (h >= 17 && h < 21) return MealTypes.dinner;
  if (h >= 21 && h < 23) return MealTypes.snack3;
  return MealTypes.breakfast;
}

class FoodDetailScreen extends StatefulWidget {
  const FoodDetailScreen({
    super.key,
    required this.food,
    this.initialMealType,
  });

  final FoodItemModel food;
  /// Якщо задано (наприклад з головної), спочатку обирається цей прийом їжі.
  final String? initialMealType;

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  late TextEditingController _amountCtrl;
  late List<ServingOption> _servingOptions;
  late ServingOption _selectedServing;
  late DateTime _entryDateTime;
  late final FavouriteFoodsRepository _favourites;

  bool _isFavourite = false;
  bool _saving = false;
  double _dailyGoalKcal = 2000;
  List<Map<String, dynamic>> _dishIngredients = [];
  bool _isEditingIngredients = false;
  List<Map<String, dynamic>> _editableIngredients = [];
  final List<TextEditingController> _ingredientGramCtrls = [];
  DocumentReference<Map<String, dynamic>>? _customDishRef;
  bool _servingOptionsReady = false;

  bool get _showIngredientsEditor =>
      _customDishRef != null &&
      (_f.source == 'custom_dish' || _f.source == 'apri_created');

  FoodItemModel get _f => widget.food;

  /// Джерело / бренд під назвою.
  String _sourceLabel(AppLocalizations l10n) {
    final brand = _f.brand?.trim();
    if (brand != null && brand.isNotEmpty) return brand;
    return _sourceLabelForSource(_f.source, l10n);
  }

  static String _sourceLabelForSource(String s, AppLocalizations l10n) {
    return switch (s) {
      'openfoodfacts' => 'Open Food Facts',
      'spoonacular' => 'Spoonacular',
      'usda' => 'USDA FoodData Central',
      'local' => l10n.foodDetailSourceLocal,
      'custom' => l10n.foodDetailSourceCustom,
      'manual' => l10n.foodDetailSourceManual,
      'custom_dish' => l10n.foodDetailSourceCustom,
      'recipe' => l10n.foodDetailSourceRecipe,
      'apri_created' => l10n.foodDetailSourceApriCreated,
      _ => s,
    };
  }

  String get calculatedKcal =>
      _totalsDisplay().kcal.toStringAsFixed(0);

  String get calculatedProt =>
      _totalsDisplay().p.toStringAsFixed(1);

  String get calculatedFat =>
      _totalsDisplay().f.toStringAsFixed(1);

  String get calculatedCarbs =>
      _totalsDisplay().c.toStringAsFixed(1);

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController();
    _entryDateTime = DateTime.now();
    _favourites = FavouriteFoodsRepository();
    _loadFavouriteFlag();
    _loadDailyGoal();
    _loadIngredients();
    _amountCtrl.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_servingOptionsReady) return;
    _servingOptions = servingOptionsForFood(
      widget.food,
      Localizations.localeOf(context),
    );
    _selectedServing = _servingOptions.first;
    _amountCtrl.text = _selectedServing.presetAmount.toStringAsFixed(0);
    _servingOptionsReady = true;
  }

  Future<void> _loadFavouriteFlag() async {
    try {
      final v = await _favourites.isFavourite(_f.id);
      if (mounted) setState(() => _isFavourite = v);
    } on Object {
      /* ignore */
    }
  }

  Future<void> _loadDailyGoal() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final snap =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final k = (snap.data()?['dailyCalories'] as num?)?.toDouble() ?? 2000;
      if (mounted) setState(() => _dailyGoalKcal = k);
    } on Object {
      /* ignore */
    }
  }

  Future<void> _loadIngredients() async {
    if (!_f.id.startsWith('customDish_')) return;
    final docId = _f.id.substring('customDish_'.length);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('customDishes')
          .doc(docId)
          .get();
      if (!doc.exists) return;
      _customDishRef = doc.reference;
      final raw = doc.data()?['ingredients'];
      final list = <Map<String, dynamic>>[];
      if (raw is List) {
        for (final e in raw) {
          if (e is! Map) continue;
          final m = Map<String, dynamic>.from(e);
          final name = m['name']?.toString().trim() ?? '';
          final g = (m['grams'] as num?)?.toDouble() ?? 0;
          if (name.isNotEmpty) {
            list.add({'name': name, 'grams': g});
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _dishIngredients = list;
        _editableIngredients =
            list.map((e) => Map<String, dynamic>.from(e)).toList();
      });
    } on Object {
      /* ignore */
    }
  }

  void _disposeIngredientGramCtrls() {
    for (final c in _ingredientGramCtrls) {
      c.dispose();
    }
    _ingredientGramCtrls.clear();
  }

  void _syncIngredientGramControllers() {
    _disposeIngredientGramCtrls();
    for (var i = 0; i < _editableIngredients.length; i++) {
      final g = (_editableIngredients[i]['grams'] as num?)?.toDouble() ?? 0;
      final c = TextEditingController(text: g.toStringAsFixed(0));
      final idx = i;
      c.addListener(() {
        final v = double.tryParse(c.text.replaceAll(',', '.'));
        if (v != null && idx < _editableIngredients.length && mounted) {
          setState(() {
            _editableIngredients[idx]['grams'] = v;
          });
        }
      });
      _ingredientGramCtrls.add(c);
    }
  }

  /// КБЖВ на 100 г готової страви з поточного списку інгредієнтів (пошук у локальній базі).
  ({double kcal100, double p100, double f100, double c100})?
      _compositePer100FromIngredientList(
          List<Map<String, dynamic>> list) {
    if (list.isEmpty) return null;
    final local = LocalFoodService();
    var totalKcal = 0.0;
    var totalProt = 0.0;
    var totalFat = 0.0;
    var totalCarbs = 0.0;
    var totalGrams = 0.0;
    for (final ing in list) {
      final name = (ing['name'] as String?)?.trim() ?? '';
      final ingGrams = (ing['grams'] as num?)?.toDouble() ?? 0;
      if (name.isEmpty || ingGrams <= 0) continue;
      totalGrams += ingGrams;
      final results = local.searchFoods(name);
      if (results.isNotEmpty) {
        final food = results.first;
        final mult = ingGrams / 100.0;
        totalKcal += (food.kcalPer100g ?? 0) * mult;
        totalProt += (food.proteinPer100g ?? 0) * mult;
        totalFat += (food.fatPer100g ?? 0) * mult;
        totalCarbs += (food.carbsPer100g ?? 0) * mult;
      }
    }
    if (totalGrams <= 0) return null;
    return (
      kcal100: totalKcal / totalGrams * 100,
      p100: totalProt / totalGrams * 100,
      f100: totalFat / totalGrams * 100,
      c100: totalCarbs / totalGrams * 100,
    );
  }

  bool get _hasIngredientMacros =>
      _customDishRef != null &&
      (_isEditingIngredients
          ? _editableIngredients.isNotEmpty
          : _dishIngredients.isNotEmpty);

  void _cancelIngredientEdit() {
    _disposeIngredientGramCtrls();
    setState(() {
      _editableIngredients =
          _dishIngredients.map((e) => Map<String, dynamic>.from(e)).toList();
      _isEditingIngredients = false;
    });
  }

  Future<void> _saveIngredients() async {
    final ref = _customDishRef;
    if (ref == null) return;

    if (_editableIngredients.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.foodDetailAddIngredientRequired)),
        );
      }
      return;
    }

    var totalKcal = 0.0;
    var totalProt = 0.0;
    var totalFat = 0.0;
    var totalCarbs = 0.0;
    var totalGrams = 0.0;

    final local = LocalFoodService();
    final firestoreIngredients = <Map<String, dynamic>>[];

    for (final ing in _editableIngredients) {
      final name = (ing['name'] as String?)?.trim() ?? '';
      final ingGrams = (ing['grams'] as num?)?.toDouble() ?? 0;
      if (name.isEmpty || ingGrams <= 0) continue;

      firestoreIngredients.add({'name': name, 'grams': ingGrams});

      final results = local.searchFoods(name);
      if (results.isNotEmpty) {
        final food = results.first;
        final mult = ingGrams / 100.0;
        totalKcal += (food.kcalPer100g ?? 0) * mult;
        totalProt += (food.proteinPer100g ?? 0) * mult;
        totalFat += (food.fatPer100g ?? 0) * mult;
        totalCarbs += (food.carbsPer100g ?? 0) * mult;
      }
      totalGrams += ingGrams;
    }

    if (firestoreIngredients.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.foodDetailCheckIngredients)),
        );
      }
      return;
    }

    if (totalGrams <= 0) return;

    try {
      await ref.update({
        'ingredients': firestoreIngredients,
        'kcalPer100g': totalKcal / totalGrams * 100,
        'proteinPer100g': totalProt / totalGrams * 100,
        'fatPer100g': totalFat / totalGrams * 100,
        'carbsPer100g': totalCarbs / totalGrams * 100,
        'totalWeightG': totalGrams,
      });

      _disposeIngredientGramCtrls();
      if (!mounted) return;
      setState(() {
        _dishIngredients = firestoreIngredients
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        _editableIngredients =
            _dishIngredients.map((e) => Map<String, dynamic>.from(e)).toList();
        _isEditingIngredients = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.foodDetailIngredientsSaved),
          backgroundColor: _primary,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
  }

  Future<void> _addIngredientToExisting() async {
    final food = await Navigator.of(context).push<FoodItemModel?>(
      MaterialPageRoute(
        builder: (_) => FoodSearchScreen(
          mode: FoodSearchMode.ingredient,
          mealType: _mealTypeForNow(),
          selectedDate: _entryDateTime,
        ),
      ),
    );
    if (!mounted) return;
    if (food == null) return;

    final l10n = context.l10n;
    final gramsCtrl = TextEditingController(text: '100');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.foodDetailGramsDialogTitle(food.name)),
        content: TextField(
          controller: gramsCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.foodDetailGramsLabel,
            suffixText: l10n.foodDetailGramsSuffix,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.foodDetailCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: _primary),
            child: Text(l10n.foodDetailAdd),
          ),
        ],
      ),
    );
    final grams = double.tryParse(gramsCtrl.text.replaceAll(',', '.'));
    gramsCtrl.dispose();
    if (!mounted) return;
    if (ok != true || grams == null || grams <= 0) return;

    setState(() {
      _editableIngredients.add({'name': food.name, 'grams': grams});
      _syncIngredientGramControllers();
    });
  }

  Widget _buildIngredientsBody(AppLocalizations l10n) {
    if (_isEditingIngredients) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...List.generate(_editableIngredients.length, (index) {
            final ing = _editableIngredients[index];
            final isLast = index == _editableIngredients.length - 1;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          ing['name'] as String? ?? '',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: TextField(
                          controller: _ingredientGramCtrls[index],
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            suffixText: l10n.foodDetailGramsSuffix,
                            isDense: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: _primary,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: _accentOrange,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _editableIngredients.removeAt(index);
                            _syncIngredientGramControllers();
                          });
                        },
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Divider(height: 1, color: Colors.grey[200]),
              ],
            );
          }),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _addIngredientToExisting,
              icon: const Icon(Icons.add, color: _primary),
              label: Text(
                l10n.foodDetailAddIngredient,
                style: const TextStyle(color: _primary),
              ),
            ),
          ),
        ],
      );
    }

    if (_dishIngredients.isEmpty) {
      return Text(
        l10n.foodDetailNoIngredientsYet,
        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: _dishIngredients.asMap().entries.map((e) {
        final isLast = e.key == _dishIngredients.length - 1;
        final grams = (e.value['grams'] as num?)?.toDouble() ?? 0.0;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      e.value['name'] as String,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  Text(
                    l10n.foodDetailIngredientGrams(grams.toStringAsFixed(0)),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (!isLast) Divider(height: 1, color: Colors.grey[200]),
          ],
        );
      }).toList(),
    );
  }

  Widget _ingredientsSectionCard(AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 0),
            child: Row(
              children: [
                const Text('🥄', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text(
                  l10n.foodDetailIngredientsTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (_isEditingIngredients) ...[
                  TextButton(
                    onPressed: _cancelIngredientEdit,
                    child: Text(
                      l10n.foodDetailCancel,
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ),
                  TextButton(
                    onPressed: _saveIngredients,
                    child: Text(
                      l10n.foodDetailSave,
                      style: const TextStyle(color: _primary),
                    ),
                  ),
                ] else
                  IconButton(
                    icon: const Icon(Icons.edit, color: _primary, size: 20),
                    onPressed: () {
                      setState(() {
                        _editableIngredients = _dishIngredients
                            .map((e) => Map<String, dynamic>.from(e))
                            .toList();
                        _isEditingIngredients = true;
                        _syncIngredientGramControllers();
                      });
                    },
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildIngredientsBody(l10n),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _disposeIngredientGramCtrls();
    _amountCtrl.dispose();
    super.dispose();
  }

  double get _amount =>
      double.tryParse(_amountCtrl.text.replaceAll(',', '.')) ?? 0;

  double _gramsFactor() {
    final amt = _amount;
    if (amt <= 0) return 0;
    if (_selectedServing.isRecipePortion &&
        _f.source == 'recipe' &&
        _f.kcalPerPortion != null) {
      return amt;
    }
    return amt / 100;
  }

  _Totals _totals() {
    if (_hasIngredientMacros) {
      final list =
          _isEditingIngredients ? _editableIngredients : _dishIngredients;
      final comp = _compositePer100FromIngredientList(list);
      if (comp != null) {
        final g = _gramsFactor();
        return _Totals(
          kcal: (comp.kcal100 * g).round(),
          p: (comp.p100 * g).round(),
          f: (comp.f100 * g).round(),
          c: (comp.c100 * g).round(),
        );
      }
    }
    if (_selectedServing.isRecipePortion &&
        _f.source == 'recipe' &&
        _f.kcalPerPortion != null) {
      final n = _amount;
      return _Totals(
        kcal: ((_f.kcalPerPortion ?? 0) * n).round(),
        p: ((_f.proteinPerPortion ?? 0) * n).round(),
        f: ((_f.fatPerPortion ?? 0) * n).round(),
        c: ((_f.carbsPerPortion ?? 0) * n).round(),
      );
    }
    final g = _gramsFactor();
    return _Totals(
      kcal: ((_f.kcalPer100g ?? 0) * g).round(),
      p: ((_f.proteinPer100g ?? 0) * g).round(),
      f: ((_f.fatPer100g ?? 0) * g).round(),
      c: ((_f.carbsPer100g ?? 0) * g).round(),
    );
  }

  ({double kcal, double p, double f, double c}) _totalsDisplay() {
    if (_hasIngredientMacros) {
      final list =
          _isEditingIngredients ? _editableIngredients : _dishIngredients;
      final comp = _compositePer100FromIngredientList(list);
      if (comp != null) {
        final g = _gramsFactor();
        return (
          kcal: comp.kcal100 * g,
          p: comp.p100 * g,
          f: comp.f100 * g,
          c: comp.c100 * g,
        );
      }
    }
    if (_selectedServing.isRecipePortion &&
        _f.source == 'recipe' &&
        _f.kcalPerPortion != null) {
      final n = _amount;
      return (
        kcal: (_f.kcalPerPortion ?? 0) * n,
        p: (_f.proteinPerPortion ?? 0).toDouble() * n,
        f: (_f.fatPerPortion ?? 0).toDouble() * n,
        c: (_f.carbsPerPortion ?? 0).toDouble() * n,
      );
    }
    final g = _gramsFactor();
    return (
      kcal: (_f.kcalPer100g ?? 0) * g,
      p: (_f.proteinPer100g ?? 0) * g,
      f: (_f.fatPer100g ?? 0) * g,
      c: (_f.carbsPer100g ?? 0) * g,
    );
  }

  int? _gramsForEntry() {
    final amt = _amount;
    if (amt <= 0) return null;
    if (_selectedServing.isRecipePortion && _f.source == 'recipe') {
      return null;
    }
    return amt.round();
  }

  void _showAddToDiaryMealSheet() {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: _bg,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                l10n.foodDetailChooseMeal,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
            ListTile(
              leading: const Text('🥣', style: TextStyle(fontSize: 22)),
              title: Text(l10n.mealLabel(MealTypes.breakfast)),
              onTap: () => _completeAddToDiary(sheetCtx, MealTypes.breakfast),
            ),
            ListTile(
              leading: const Text('🥪', style: TextStyle(fontSize: 22)),
              title: Text(l10n.mealLabel(MealTypes.snack)),
              onTap: () => _completeAddToDiary(sheetCtx, MealTypes.snack),
            ),
            ListTile(
              leading: const Text('🍽', style: TextStyle(fontSize: 22)),
              title: Text(l10n.mealLabel(MealTypes.lunch)),
              onTap: () => _completeAddToDiary(sheetCtx, MealTypes.lunch),
            ),
            ListTile(
              leading: const Text('🌙', style: TextStyle(fontSize: 22)),
              title: Text(l10n.mealLabel(MealTypes.dinner)),
              onTap: () => _completeAddToDiary(sheetCtx, MealTypes.dinner),
            ),
            SizedBox(height: MediaQuery.paddingOf(sheetCtx).bottom + 8),
          ],
        ),
      ),
    );
  }

  Future<void> _completeAddToDiary(
    BuildContext sheetCtx,
    String mealType,
  ) async {
    Navigator.pop(sheetCtx);
    if (!mounted) return;
    await _persistToDiary(mealType: mealType);
  }

  Future<void> _persistToDiary({required String mealType}) async {
    final t = _totals();
    if (t.kcal < 0) return;
    final dash = context.read<DashboardBloc>();
    final day = DateTime(
      _entryDateTime.year,
      _entryDateTime.month,
      _entryDateTime.day,
    );
    setState(() => _saving = true);
    try {
      final repo = NutritionRepository();
      await repo.addMealEntryForDate(
        date: day,
        mealType: mealType,
        foodName: _f.name,
        calories: t.kcal,
        proteins: t.p,
        fats: t.f,
        carbs: t.c,
        grams: _gramsForEntry(),
      );
      await repo.trackFoodUsage(_f);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.foodDetailAddedToJournal),
          backgroundColor: _primary,
        ),
      );
      Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        dash.add(DashboardLoadRequested(date: day));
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

  Future<void> _pickDateTime() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _entryDateTime,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_entryDateTime),
    );
    if (t == null || !mounted) return;
    setState(() {
      _entryDateTime = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    });
  }

  Future<void> _toggleFavourite() async {
    try {
      await _favourites.setFavourite(_f, !_isFavourite);
      if (mounted) setState(() => _isFavourite = !_isFavourite);
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.foodDetailFavouriteUpdateFailed)),
        );
      }
    }
  }

  Widget _sectionCard({
    required String title,
    required String icon,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Text(icon, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _macroRow(
    String label,
    String value,
    String unit,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 14)),
          const Spacer(),
          Text(
            '$value $unit',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniDonut(AppLocalizations l10n) {
    final prot = double.tryParse(calculatedProt) ?? 0;
    final carbs = double.tryParse(calculatedCarbs) ?? 0;
    final fat = double.tryParse(calculatedFat) ?? 0;
    final total = prot + carbs + fat;
    if (total <= 0) {
      return Center(
        child: Text(
          l10n.foodDetailNoMacroData,
          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
        ),
      );
    }

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 35,
        sections: [
          PieChartSectionData(
            value: prot,
            color: const Color(0xFFE53935),
            radius: 20,
            showTitle: false,
          ),
          PieChartSectionData(
            value: carbs,
            color: const Color(0xFF1E88E5),
            radius: 20,
            showTitle: false,
          ),
          PieChartSectionData(
            value: fat,
            color: const Color(0xFFFDD835),
            radius: 20,
            showTitle: false,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateLabel = _formatEntryDateTime(_entryDateTime, l10n);
    final gramsSuffix = l10n.foodDetailGramsSuffix;
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            title: Text(
              _f.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  _isFavourite ? Icons.star : Icons.star_border,
                  color: Colors.white,
                ),
                onPressed: _toggleFavourite,
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: _primary,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 48),
                    if (_f.imageUrl != null && _f.imageUrl!.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          _f.imageUrl!,
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.restaurant,
                            size: 80,
                            color: Colors.white54,
                          ),
                        ),
                      )
                    else
                      const Icon(
                        Icons.restaurant,
                        size: 80,
                        color: Colors.white54,
                      ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                  child: Text(
                    _f.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(
                    _sourceLabel(l10n),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 100,
                        child: TextField(
                          controller: _amountCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: l10n.foodDetailAmountLabel,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: _primary,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: _primary, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<ServingOption>(
                              value: _selectedServing,
                              isExpanded: true,
                              items: _servingOptions
                                  .map(
                                    (s) => DropdownMenuItem<ServingOption>(
                                      value: s,
                                      child: Text(
                                        s.label,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (s) {
                                if (s == null) return;
                                setState(() {
                                  _selectedServing = s;
                                  _amountCtrl.text =
                                      s.presetAmount.toStringAsFixed(0);
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Text(
                    l10n.foodDetailMealChosenAfterAdd,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: GestureDetector(
                    onTap: _pickDateTime,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 18,
                            color: _primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              dateLabel,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                          Icon(Icons.chevron_right, color: Colors.grey[400]),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_showIngredientsEditor) _ingredientsSectionCard(l10n),
                _sectionCard(
                  title: l10n.foodDetailEnergyTitle,
                  icon: '🔥',
                  child: Row(
                    children: [
                      Text(
                        l10n.foodDetailKcalValue(calculatedKcal),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: _primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.foodDetailKcalGoal(
                          _dailyGoalKcal.toStringAsFixed(0),
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                _sectionCard(
                  title: l10n.foodDetailNutrientsTitle,
                  icon: '📊',
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 120,
                        child: _buildMiniDonut(l10n),
                      ),
                      const SizedBox(height: 16),
                      _macroRow(
                        l10n.foodDetailProtein,
                        calculatedProt,
                        gramsSuffix,
                        const Color(0xFFE53935),
                      ),
                      _macroRow(
                        l10n.foodDetailCarbs,
                        calculatedCarbs,
                        gramsSuffix,
                        const Color(0xFF1E88E5),
                      ),
                      _macroRow(
                        l10n.foodDetailFat,
                        calculatedFat,
                        gramsSuffix,
                        const Color(0xFFFDD835),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    16 + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _showAddToDiaryMealSheet,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            _primary.withValues(alpha: 0.6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              l10n.foodDetailAddToJournal,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatEntryDateTime(DateTime d, AppLocalizations l10n) {
    final month = switch (d.month) {
      1 => l10n.monthJanuary,
      2 => l10n.monthFebruary,
      3 => l10n.monthMarch,
      4 => l10n.monthApril,
      5 => l10n.monthMay,
      6 => l10n.monthJune,
      7 => l10n.monthJuly,
      8 => l10n.monthAugust,
      9 => l10n.monthSeptember,
      10 => l10n.monthOctober,
      11 => l10n.monthNovember,
      12 => l10n.monthDecember,
      _ => '',
    };
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return l10n.foodDetailDateTimeFormat(
      '${d.day}',
      month,
      '${d.year}',
      '$hh:$mm',
    );
  }
}

class _Totals {
  const _Totals({
    required this.kcal,
    required this.p,
    required this.f,
    required this.c,
  });
  final int kcal;
  final int p;
  final int f;
  final int c;
}
