import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n_ext.dart';
import '../../../l10n/meal_l10n.dart';
import '../../dashboard/bloc/dashboard_bloc.dart';
import '../../recipes/models/food_item_model.dart';
import '../repository/nutrition_repository.dart';
import '../smart_serving_options.dart';

const Color _bgQuickAdd = Color(0xFFFAFAF8);
const Color _primaryQuickAdd = Color(0xFF2D5A27);

class _SaveTotals {
  const _SaveTotals({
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

/// Швидке додавання їжі з пошуку (без переходу на екран деталей).
class QuickAddBottomSheet extends StatefulWidget {
  const QuickAddBottomSheet({
    super.key,
    required this.food,
    required this.mealType,
    required this.selectedDate,
    this.onAdded,
  });

  final FoodItemModel food;
  final String mealType;
  final DateTime selectedDate;
  final VoidCallback? onAdded;

  static Future<void> show(
    BuildContext context, {
    required FoodItemModel food,
    required String mealType,
    required DateTime selectedDate,
    VoidCallback? onAdded,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => QuickAddBottomSheet(
        food: food,
        mealType: mealType,
        selectedDate: selectedDate,
        onAdded: onAdded,
      ),
    );
  }

  @override
  State<QuickAddBottomSheet> createState() => _QuickAddBottomSheetState();
}

class _QuickAddBottomSheetState extends State<QuickAddBottomSheet> {
  late TextEditingController _amountController;
  List<ServingOption> _servingOptions = const [];
  ServingOption? _selectedServing;
  bool _saving = false;
  bool _servingOptionsReady = false;

  FoodItemModel get _f => widget.food;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _amountController.addListener(() => setState(() {}));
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
    _amountController.text =
        _selectedServing!.presetAmount.toStringAsFixed(0);
    _servingOptionsReady = true;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double get _amount =>
      double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0;

  double _gramsFactor() {
    final amt = _amount;
    if (amt <= 0) return 0;
    if (_selectedServing!.isRecipePortion &&
        _f.source == 'recipe' &&
        _f.kcalPerPortion != null) {
      return amt;
    }
    return amt / 100;
  }

  _SaveTotals _totals() {
    if (_selectedServing!.isRecipePortion &&
        _f.source == 'recipe' &&
        _f.kcalPerPortion != null) {
      final n = _amount;
      return _SaveTotals(
        kcal: ((_f.kcalPerPortion ?? 0) * n).round(),
        p: ((_f.proteinPerPortion ?? 0) * n).round(),
        f: ((_f.fatPerPortion ?? 0) * n).round(),
        c: ((_f.carbsPerPortion ?? 0) * n).round(),
      );
    }
    final g = _gramsFactor();
    return _SaveTotals(
      kcal: ((_f.kcalPer100g ?? 0) * g).round(),
      p: ((_f.proteinPer100g ?? 0) * g).round(),
      f: ((_f.fatPer100g ?? 0) * g).round(),
      c: ((_f.carbsPer100g ?? 0) * g).round(),
    );
  }

  ({double kcal, double p, double f, double c}) _totalsDisplay() {
    if (_selectedServing!.isRecipePortion &&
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
    if (_selectedServing!.isRecipePortion && _f.source == 'recipe') {
      return null;
    }
    return amt.round();
  }

  String get _kcal =>
      _totalsDisplay().kcal.toStringAsFixed(0);

  String get _prot =>
      _totalsDisplay().p.toStringAsFixed(1);

  String get _fat =>
      _totalsDisplay().f.toStringAsFixed(1);

  String get _carbs =>
      _totalsDisplay().c.toStringAsFixed(1);

  Future<void> _onAdd() async {
    if (!mounted || _amount <= 0 || _saving) return;

    DashboardBloc? dashboardBloc;
    try {
      dashboardBloc = context.read<DashboardBloc>();
    } catch (e) {
      debugPrint('QuickAdd: DashboardBloc unavailable before save: $e');
    }

    final t = _totals();
    setState(() => _saving = true);

    var poppedSuccessfully = false;
    try {
      final repo = NutritionRepository();
      final day = DateTime(
        widget.selectedDate.year,
        widget.selectedDate.month,
        widget.selectedDate.day,
      );
      await repo.addMealEntryForDate(
        date: day,
        mealType: widget.mealType,
        foodName: _f.name,
        calories: t.kcal,
        proteins: t.p,
        fats: t.f,
        carbs: t.c,
        grams: _gramsForEntry(),
      );
      await repo.trackFoodUsage(_f);

      if (!mounted) return;

      Navigator.of(context).pop();
      poppedSuccessfully = true;

      widget.onAdded?.call();

      WidgetsBinding.instance.addPostFrameCallback((_) {
          dashboardBloc?.add(
              DashboardLoadRequested(
                date: DateTime(
                  widget.selectedDate.year,
                  widget.selectedDate.month,
                  widget.selectedDate.day,
                ),
              ),
            );
      });
    } catch (e) {
      debugPrint('QuickAdd error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted && !poppedSuccessfully) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_servingOptionsReady || _selectedServing == null) {
      return const SizedBox.shrink();
    }
    final selectedServing = _selectedServing!;
    final l10n = context.l10n;
    final mealLabel = l10n.mealLabel(widget.mealType);
    final hasImg =
        _f.imageUrl != null && _f.imageUrl!.trim().isNotEmpty;
    final k100 = _f.kcalPer100g;

    return Container(
      decoration: const BoxDecoration(
        color: _bgQuickAdd,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: hasImg
                        ? Image.network(
                            _f.imageUrl!,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _placeholder(),
                          )
                        : _placeholder(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _f.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          k100 != null
                              ? l10n.kcalPer100g('${k100.round()}')
                              : l10n.noCaloriesPer100g,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: l10n.quantity,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: _primaryQuickAdd, width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedServing.label,
                          isExpanded: true,
                          items: _servingOptions
                              .map(
                                (o) => DropdownMenuItem<String>(
                                  value: o.label,
                                  child: Text(o.label),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val == null) return;
                            final opt =
                                _servingOptions.firstWhere((o) => o.label == val);
                            setState(() {
                              _selectedServing = opt;
                              _amountController.text =
                                  opt.presetAmount.toStringAsFixed(0);
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _primaryQuickAdd.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NutrVal('🔥', _kcal, l10n.kcalShort),
                    _divider(),
                    _NutrVal('🥩', _prot, l10n.proteinsShort),
                    _divider(),
                    _NutrVal('🧈', _fat, l10n.fatsShort),
                    _divider(),
                    _NutrVal('🌾', _carbs, l10n.carbsShort),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryQuickAdd,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        _primaryQuickAdd.withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _saving ? null : _onAdd,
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
                          l10n.addToMeal(mealLabel),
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
      ),
    );
  }

  Widget _placeholder() => Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.fastfood, color: Colors.grey),
      );

  Widget _divider() => Container(
        width: 1,
        height: 32,
        color: Colors.grey[300],
      );

  Widget _NutrVal(String emoji, String val, String label) => Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          Text(
            val,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
          ),
        ],
      );
}
