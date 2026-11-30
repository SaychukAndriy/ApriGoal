import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme.dart';
import '../../../l10n/l10n_ext.dart';
import '../../dashboard/bloc/dashboard_bloc.dart';
import '../repository/nutrition_repository.dart';

const _primary = Color(0xFF2D5A27);
const _macroFill = Color(0xFFF5F5F5);
const _bg = Color(0xFFFAFAF8);

/// Аргументи маршруту [ManualEntryScreen] (прийом їжі та день журналу).
class ManualEntryScreenArgs {
  const ManualEntryScreenArgs({
    required this.mealType,
    required this.selectedDate,
  });

  final String mealType;
  final DateTime selectedDate;
}

class ManualEntryScreen extends StatefulWidget {
  const ManualEntryScreen({
    super.key,
    required this.args,
  });

  final ManualEntryScreenArgs args;

  @override
  State<ManualEntryScreen> createState() => _ManualEntryScreenState();
}

class _ManualEntryScreenState extends State<ManualEntryScreen> {
  final _repo = NutritionRepository();
  late TextEditingController _name;
  late TextEditingController _amount;
  late TextEditingController _kcal;
  late TextEditingController _protein;
  late TextEditingController _fat;
  late TextEditingController _carbs;
  late TextEditingController _sugar;
  late TextEditingController _satFat;
  late TextEditingController _fiber;
  late TextEditingController _sodium;
  late TextEditingController _cholesterol;
  late TextEditingController _potassium;

  String _unit = 'g';
  bool _saveMyDishes = true;
  bool _saveDiary = true;
  bool _saving = false;

  static const _unitKeys = ['g', 'ml', 'serving', 'piece'];

  String _unitLabel(String key) {
    final l10n = context.l10n;
    return switch (key) {
      'g' => l10n.unitG,
      'ml' => l10n.unitMl,
      'serving' => l10n.unitServing,
      'piece' => l10n.unitPiece,
      _ => key,
    };
  }

  void _refreshValid() => setState(() {});

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _amount = TextEditingController(text: '100');
    _kcal = TextEditingController();
    _protein = TextEditingController();
    _fat = TextEditingController();
    _carbs = TextEditingController();
    _sugar = TextEditingController();
    _satFat = TextEditingController();
    _fiber = TextEditingController();
    _sodium = TextEditingController();
    _cholesterol = TextEditingController();
    _potassium = TextEditingController();
    for (final c in [
      _name,
      _amount,
      _kcal,
      _protein,
      _fat,
      _carbs,
      _sugar,
      _satFat,
      _fiber,
      _sodium,
      _cholesterol,
      _potassium,
    ]) {
      c.addListener(_refreshValid);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _kcal.dispose();
    _protein.dispose();
    _fat.dispose();
    _carbs.dispose();
    _sugar.dispose();
    _satFat.dispose();
    _fiber.dispose();
    _sodium.dispose();
    _cholesterol.dispose();
    _potassium.dispose();
    super.dispose();
  }

  double? _parseDouble(String raw) {
    final t = raw.trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    return double.tryParse(t);
  }

  double? _optionalDouble(TextEditingController c) => _parseDouble(c.text);

  bool get _formOk {
    final nameOk = _name.text.trim().isNotEmpty;
    final k = _parseDouble(_kcal.text);
    final kcalOk = k != null && k > 0;
    final amt = _parseDouble(_amount.text);
    final amtOk = amt != null && amt > 0;
    final targetOk = _saveMyDishes || _saveDiary;
    return nameOk && kcalOk && amtOk && targetOk;
  }

  double _per100(double portionVal, double amount) {
    return portionVal * 100.0 / amount;
  }

  Future<void> _save() async {
    if (!_formOk || _saving) return;
    final name = _name.text.trim();
    final amount = _parseDouble(_amount.text)!;
    final kcalPortion = _parseDouble(_kcal.text)!;
    final pPortion = _optionalDouble(_protein) ?? 0;
    final fPortion = _optionalDouble(_fat) ?? 0;
    final cPortion = _optionalDouble(_carbs) ?? 0;

    final k100 = _per100(kcalPortion, amount);
    final p100 = pPortion > 0 ? _per100(pPortion, amount) : null;
    final f100 = fPortion > 0 ? _per100(fPortion, amount) : null;
    final c100 = cPortion > 0 ? _per100(cPortion, amount) : null;

    double? normOptional(TextEditingController c) {
      final v = _optionalDouble(c);
      if (v == null || v <= 0) return null;
      return _per100(v, amount);
    }

    setState(() => _saving = true);
    try {
      if (_saveMyDishes) {
        await _repo.addManualCustomDish(
          name: name,
          kcalPer100g: k100,
          unit: _unit,
          proteinPer100g: p100,
          fatPer100g: f100,
          carbsPer100g: c100,
          sugar: normOptional(_sugar),
          saturatedFat: normOptional(_satFat),
          fiber: normOptional(_fiber),
          sodium: normOptional(_sodium),
          cholesterol: normOptional(_cholesterol),
          potassium: normOptional(_potassium),
        );
      }
      if (_saveDiary) {
        final day = DateTime(
          widget.args.selectedDate.year,
          widget.args.selectedDate.month,
          widget.args.selectedDate.day,
        );
        await _repo.addMealEntryForDate(
          date: day,
          mealType: widget.args.mealType,
          foodName: name,
          calories: kcalPortion.round(),
          proteins: pPortion.round(),
          fats: fPortion.round(),
          carbs: cPortion.round(),
          grams: amount.round(),
        );
      }
      if (!mounted) return;
      context.read<DashboardBloc>().add(DashboardLoadRequested(
            locale: Localizations.localeOf(context),
          ));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.savedExclamation),
          backgroundColor: _primary,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _nutrientCard(String label, TextEditingController c) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: _macroFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: ApriGoalColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: c,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              hintText: '0',
              isDense: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailField(String label, TextEditingController c) {
    return TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        hintText: '0',
        filled: true,
        fillColor: _macroFill,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primary, width: 1.2),
        ),
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    return FilterChip(
      showCheckmark: false,
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : ApriGoalColors.textPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
      selected: selected,
      onSelected: onSelected,
      selectedColor: _primary,
      checkmarkColor: Colors.white,
      backgroundColor: const Color(0xFFEEEEEE),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canSave = _formOk && !_saving;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: Text(l10n.manualEntryTitle),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _name,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: l10n.productOrDishNameHint,
                        filled: true,
                        fillColor: ApriGoalColors.surfaceVariant,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _amount,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: l10n.quantity,
                              filled: true,
                              fillColor: ApriGoalColors.surfaceVariant,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: l10n.unitLabel,
                              filled: true,
                              fillColor: ApriGoalColors.surfaceVariant,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _unit,
                                isExpanded: true,
                                isDense: true,
                                items: [
                                  for (final u in _unitKeys)
                                    DropdownMenuItem(
                                      value: u,
                                      child: Text(_unitLabel(u)),
                                    ),
                                ],
                                onChanged: (v) {
                                  if (v != null) setState(() => _unit = v);
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      l10n.mainNutrients,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: ApriGoalColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.45,
                      children: [
                        _nutrientCard(l10n.caloriesKcal, _kcal),
                        _nutrientCard(l10n.proteinG, _protein),
                        _nutrientCard(l10n.fatG, _fat),
                        _nutrientCard(l10n.carbsG, _carbs),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(
                        l10n.detailedNutrients,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      initiallyExpanded: false,
                      children: [
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 2.8,
                          children: [
                            _detailField(l10n.sugarG, _sugar),
                            _detailField(l10n.saturatedFatG, _satFat),
                            _detailField(l10n.fiberG, _fiber),
                            _detailField(l10n.sodiumMg, _sodium),
                            _detailField(l10n.cholesterolMg, _cholesterol),
                            _detailField(l10n.potassiumMg, _potassium),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.saveTo,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        _chip(
                          label: _saveMyDishes
                              ? l10n.myDishesSelected
                              : l10n.myDishes,
                          selected: _saveMyDishes,
                          onSelected: (v) => setState(() => _saveMyDishes = v),
                        ),
                        _chip(
                          label: _saveDiary
                              ? l10n.diaryTodaySelected
                              : l10n.diaryToday,
                          selected: _saveDiary,
                          onSelected: (v) => setState(() => _saveDiary = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 88),
                  ],
                ),
              ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: canSave ? _save : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _primary,
                    disabledBackgroundColor: Colors.grey.shade400,
                    foregroundColor: Colors.white,
                    disabledForegroundColor: Colors.white70,
                    padding: const EdgeInsets.symmetric(vertical: 16),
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
                          l10n.save,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
