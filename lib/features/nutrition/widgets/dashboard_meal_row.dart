import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/icons/apri_phosphor_icons.dart';
import '../../../core/theme.dart';
import '../../../l10n/l10n_ext.dart';
import '../../../l10n/meal_l10n.dart';
import '../../../core/widgets/apri_icon_badge.dart';
import '../../dashboard/bloc/dashboard_bloc.dart';
import '../../dashboard/repository/dashboard_repository.dart';
import '../repository/nutrition_repository.dart';
import 'dashboard_food_search_sheet.dart';
import 'meal_detail_bottom_sheet.dart';

/// Рядок прийому їжі на головній (розгортання, інфо, додати їжу).
class DashboardMealRow extends StatefulWidget {
  const DashboardMealRow({
    super.key,
    required this.slot,
    required this.selectedDate,
  });

  final DashboardMealSlot slot;
  final DateTime selectedDate;

  @override
  State<DashboardMealRow> createState() => _DashboardMealRowState();
}

class _DashboardMealRowState extends State<DashboardMealRow> {
  bool _expanded = false;
  final _nutritionRepo = NutritionRepository();

  DateTime get _day =>
      DateTime(widget.selectedDate.year, widget.selectedDate.month, widget.selectedDate.day);

  String _entrySubtitle(DashboardMealEntry e) {
    final l10n = context.l10n;
    final g = e.grams;
    if (g != null) {
      return l10n.entrySubtitleWithGrams(
        e.name,
        '$g',
        '${e.calories}',
      );
    }
    return l10n.entrySubtitle(e.name, '${e.calories}');
  }

  Future<void> _openSearch() async {
    final dashBloc = context.read<DashboardBloc>();
    await DashboardFoodSearchSheet.open(
      context,
      mealType: widget.slot.slotId,
      selectedDate: widget.selectedDate,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      dashBloc.add(DashboardLoadRequested(
        date: _day,
        locale: Localizations.localeOf(context),
      ));
    });
  }

  void _openEntryActions(String mealType, DashboardMealEntry e) {
    final l10n = context.l10n;
    final dashBloc = context.read<DashboardBloc>();
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: Color(0xFFC8541A)),
              title: Text(l10n.delete),
              onTap: () {
                Navigator.pop(sheetCtx);
                WidgetsBinding.instance.addPostFrameCallback((_) async {
                  if (!mounted) return;
                  try {
                    await _nutritionRepo.removeMealEntryAt(
                      date: widget.selectedDate,
                      mealType: mealType,
                      entryIndex: e.entryIndex,
                    );
                    if (!mounted) return;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      dashBloc.add(DashboardLoadRequested(
        date: _day,
        locale: Localizations.localeOf(context),
      ));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.deleted)),
                      );
                    });
                  } catch (err) {
                    if (!mounted) return;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('$err')),
                      );
                    });
                  }
                });
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.scale_outlined, color: Color(0xFF2D5A27)),
              title: Text(l10n.changeQuantity),
              onTap: () {
                Navigator.pop(sheetCtx);
                WidgetsBinding.instance.addPostFrameCallback((_) async {
                  if (!mounted) return;
                  final newGrams = await showDialog<int?>(
                    context: context,
                    useRootNavigator: true,
                    builder: (_) => _DashboardEditGramsDialog(
                      initialGrams: e.grams ?? 100,
                    ),
                  );
                  if (!mounted) return;
                  if (newGrams == null) return;
                  try {
                    await _nutritionRepo.updateMealEntryGramsAt(
                      date: widget.selectedDate,
                      mealType: mealType,
                      entryIndex: e.entryIndex,
                      newGrams: newGrams,
                    );
                    if (!mounted) return;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      dashBloc.add(DashboardLoadRequested(
        date: _day,
        locale: Localizations.localeOf(context),
      ));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.quantityUpdated)),
                      );
                    });
                  } catch (err) {
                    if (!mounted) return;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('$err')),
                      );
                    });
                  }
                });
              },
            ),
            ListTile(
              title: Text(l10n.close),
              onTap: () => Navigator.pop(sheetCtx),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final slot = widget.slot;
    final mealTitle = l10n.mealLabel(slot.slotId);
    final totalKcal =
        slot.entries.fold<double>(0, (sum, e) => sum + e.calories).round();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ApriIconBadge(icon: apriMealSlotIcon(slot.slotId)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            mealTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.kcalValue('$totalKcal'),
                            style: const TextStyle(
                              fontSize: 13,
                              color: ApriGoalColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: ApriGoalColors.textSecondary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => MealDetailBottomSheet.show(
                        context,
                        mealTitle: mealTitle,
                        entries: slot.entries,
                      ),
                      icon: const Icon(Icons.info_outline_rounded),
                      tooltip: l10n.detailsTooltip,
                      color: ApriGoalColors.textSecondary,
                      constraints: const BoxConstraints(
                          minWidth: 40, minHeight: 40),
                      padding: EdgeInsets.zero,
                    ),
                    IconButton(
                      onPressed: _openSearch,
                      icon: const Icon(Icons.add_rounded),
                      tooltip: l10n.addTooltip,
                      color: ApriGoalColors.primary,
                      constraints: const BoxConstraints(
                          minWidth: 40, minHeight: 40),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ),
            if (_expanded) ...[
              const Divider(height: 1),
              if (slot.entries.isEmpty)
                Padding(
                  padding:
                      const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Text(
                    l10n.emptyMeal,
                    style: const TextStyle(color: ApriGoalColors.textSecondary),
                  ),
                )
              else
                ...slot.entries.map(
                  (e) => InkWell(
                    onTap: () => _openEntryActions(slot.slotId, e),
                    onLongPress: () => _openEntryActions(slot.slotId, e),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Text(
                        _entrySubtitle(e),
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

/// Діалог «нові грами»: [TextEditingController] належить [State] і
/// [dispose]-иться лише після повного зняття route — без використання контролера
/// під час анімації закриття (див. crash «used after being disposed»).
class _DashboardEditGramsDialog extends StatefulWidget {
  const _DashboardEditGramsDialog({required this.initialGrams});

  final int initialGrams;

  @override
  State<_DashboardEditGramsDialog> createState() =>
      _DashboardEditGramsDialogState();
}

class _DashboardEditGramsDialogState extends State<_DashboardEditGramsDialog> {
  late final TextEditingController _ctrl =
      TextEditingController(text: '${widget.initialGrams}');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _cancel() => Navigator.pop<int?>(context, null);

  void _save() {
    final parsed = int.tryParse(_ctrl.text.trim().replaceAll(',', '.'));
    if (parsed == null || parsed <= 0) {
      Navigator.pop<int?>(context, null);
      return;
    }
    Navigator.pop<int?>(context, parsed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const primary = Color(0xFF2D5A27);
    return AlertDialog(
      title: Text(l10n.newGramsTitle),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: false),
        decoration: InputDecoration(
          labelText: l10n.gramsLabel,
          suffixText: l10n.unitG,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _cancel,
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: primary),
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
