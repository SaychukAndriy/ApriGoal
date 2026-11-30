import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/apri_icon_badge.dart';
import '../../../l10n/l10n_ext.dart';
import '../../nutrition/models/recipe_item.dart';
import '../../nutrition/widgets/dashboard_meal_row.dart';
import '../../nutrition/widgets/quick_add_bottom_sheet.dart';
import '../../recipes/screens/barcode_scanner_screen.dart';
import '../../recipes/services/open_food_facts_service.dart';
import '../bloc/dashboard_bloc.dart';
import '../repository/dashboard_repository.dart';

String _mealTypeByClock() {
  final h = DateTime.now().hour;
  if (h >= 6 && h < 10) return MealTypes.breakfast;
  if (h >= 10 && h < 12) return MealTypes.snack;
  if (h >= 12 && h < 15) return MealTypes.lunch;
  if (h >= 15 && h < 17) return MealTypes.snack2;
  if (h >= 17 && h < 21) return MealTypes.dinner;
  if (h >= 21 && h < 23) return MealTypes.snack3;
  return MealTypes.snack;
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

const _macroBarBlue = Color(0xFF3A5A8C);

Color _getDayDotColor(double consumed, double goal) {
  if (consumed <= 0 || goal <= 0) return Colors.transparent;
  final pct = consumed / goal * 100;
  if (pct < 80) return const Color(0xFFFFC107);
  if (pct <= 105) return const Color(0xFF2D5A27);
  return const Color(0xFFE53935);
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loadingBarcode = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DashboardBloc>().add(DashboardLoadRequested(
            locale: Localizations.localeOf(context),
          ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ApriGoalColors.background,
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, s) {
          if (s.loading) {
            return const Center(
              child: CircularProgressIndicator(color: ApriGoalColors.primary),
            );
          }

          final selected = s.selectedDate ?? DateTime.now();
          final today = DateTime.now();
          final limit = s.dailyCalories <= 0 ? 1 : s.dailyCalories;
          final pctConsumed = (s.caloriesConsumed / limit * 100).round().clamp(0, 999);
          final ringFrac =
              (s.caloriesConsumed / limit).clamp(0.0, 1.0).toDouble();

          return RefreshIndicator(
            color: ApriGoalColors.primary,
            onRefresh: () async {
              context.read<DashboardBloc>().add(DashboardLoadRequested(
            locale: Localizations.localeOf(context),
          ));
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                if (_loadingBarcode)
                  const SliverToBoxAdapter(
                    child: LinearProgressIndicator(
                      minHeight: 2,
                      color: ApriGoalColors.primary,
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      MediaQuery.paddingOf(context).top + 10,
                      16,
                      8,
                    ),
                    child: _WeekCalendarHeader(
                      selected: selected,
                      today: today,
                      stripCaloriesByDayId: s.stripCaloriesByDayId,
                      dailyGoal: s.dailyCalories.toDouble(),
                      onSelect: (d) {
                        context
                            .read<DashboardBloc>()
                            .add(DashboardDateSelected(d));
                      },
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: _CalorieRingRow(
                      consumed: s.caloriesConsumed,
                      limit: s.dailyCalories,
                      pct: pctConsumed,
                      ringFraction: ringFrac,
                      activityKcal: s.activityBurnEstimate,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _MacroRows(
                      proteinsCur: s.proteinsG,
                      proteinsGoal: s.targetProteinG,
                      fatsCur: s.fatsG,
                      fatsGoal: s.targetFatG,
                      carbsCur: s.carbsG,
                      carbsGoal: s.targetCarbsG,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                    child: _QuickActionsRow(
                      onAddFood: () => context.go('/nutrition'),
                      onBarcode: () async {
                        final selectedDate = selected;
                        final code = await Navigator.push<String>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BarcodeScannerScreen(),
                          ),
                        );
                        if (!mounted || code == null || code.isEmpty) return;
                        setState(() => _loadingBarcode = true);
                        final food =
                            await OpenFoodFactsService().lookupBarcode(code);
                        if (!mounted) return;
                        setState(() => _loadingBarcode = false);
                        if (food != null) {
                          await QuickAddBottomSheet.show(
                            context,
                            food: food,
                            mealType: _mealTypeByClock(),
                            selectedDate: selectedDate,
                            onAdded: () {
                              context
                                  .read<DashboardBloc>()
                                  .add(DashboardLoadRequested());
                            },
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.l10n.barcodeProductNotFound),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        }
                      },
                      onCamera: () => context.go('/vision'),
                      onApri: () => context.go('/vision'),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Text(
                      context.l10n.mealsSectionTitle,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: ApriGoalColors.textPrimary,
                          ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final slot = s.mealSlots[i];
                      return DashboardMealRow(
                        slot: slot,
                        selectedDate: selected,
                      );
                    },
                    childCount: s.mealSlots.length,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: _WaterAccordion(
                      percent: s.waterPercentRounded,
                      ml: s.waterMl,
                      goalFraction: s.waterGoalFraction,
                      onAdd: (d) => context
                          .read<DashboardBloc>()
                          .add(DashboardWaterAddMl(d)),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: _DashboardActivitySection(
                      currentBurnKcal: s.activityBurnEstimate,
                      onSaved: () => context
                          .read<DashboardBloc>()
                          .add(DashboardLoadRequested()),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 100),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DashboardActivitySection extends StatefulWidget {
  const _DashboardActivitySection({
    required this.currentBurnKcal,
    required this.onSaved,
  });

  final int currentBurnKcal;
  final VoidCallback onSaved;

  @override
  State<_DashboardActivitySection> createState() =>
      _DashboardActivitySectionState();
}

class _DashboardActivitySectionState extends State<_DashboardActivitySection> {
  static const _primaryGreen = Color(0xFF2D5A27);

  static const _presets = <({IconData icon, int kcal})>[
    (icon: PhosphorIconsLight.personSimpleWalk, kcal: 120),
    (icon: PhosphorIconsLight.personSimpleRun, kcal: 350),
    (icon: PhosphorIconsLight.barbell, kcal: 250),
    (icon: PhosphorIconsLight.flowerLotus, kcal: 100),
    (icon: PhosphorIconsLight.bicycle, kcal: 280),
    (icon: PhosphorIconsLight.personSimpleSwim, kcal: 300),
  ];

  int? _selectedKcal;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (_presets.any((p) => p.kcal == widget.currentBurnKcal)) {
      _selectedKcal = widget.currentBurnKcal;
    }
  }

  @override
  void didUpdateWidget(covariant _DashboardActivitySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentBurnKcal != widget.currentBurnKcal &&
        _presets.any((p) => p.kcal == widget.currentBurnKcal)) {
      setState(() => _selectedKcal = widget.currentBurnKcal);
    }
  }

  Future<void> _save() async {
    final k = _selectedKcal;
    if (k == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.selectActivity)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await DashboardRepository().setActivityBurnEstimate(k);
      if (!mounted) return;
      widget.onSaved();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.saved)),
      );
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
    final presetLabels = [
      l10n.activityWalking,
      l10n.activityRunning,
      l10n.activityStrength,
      l10n.activityYoga,
      l10n.activityCycling,
      l10n.activitySwimming,
    ];
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const ApriIconBadge(icon: PhosphorIconsLight.lightning),
                const SizedBox(width: 8),
                Text(
                  l10n.activityTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: ApriGoalColors.textPrimary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.activitySectionHint,
              style: const TextStyle(
                fontSize: 12,
                color: ApriGoalColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.05,
              ),
              itemCount: _presets.length,
              itemBuilder: (context, i) {
                final p = _presets[i];
                final sel = _selectedKcal == p.kcal;
                return InkWell(
                  onTap: () => setState(() => _selectedKcal = p.kcal),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    decoration: BoxDecoration(
                      color: sel
                          ? _primaryGreen.withValues(alpha: 0.12)
                          : ApriGoalColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: sel ? _primaryGreen : ApriGoalColors.divider,
                        width: sel ? 2 : 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ApriIconBadge(icon: p.icon),
                        const SizedBox(height: 4),
                        Text(
                          presetLabels[i],
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color:
                                sel ? _primaryGreen : ApriGoalColors.textPrimary,
                          ),
                        ),
                        Text(
                          l10n.activityKcalEstimate('${p.kcal}'),
                          style: const TextStyle(
                            fontSize: 10,
                            color: ApriGoalColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: _primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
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
                  : Text(l10n.saveWorkout),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekCalendarHeader extends StatefulWidget {
  const _WeekCalendarHeader({
    required this.selected,
    required this.today,
    required this.stripCaloriesByDayId,
    required this.dailyGoal,
    required this.onSelect,
  });

  static const _dotGreen = Color(0xFF2D5A27);
  static const _dayCellWidth = 50.0;
  static const _stripLookbackDays = 90;

  final DateTime selected;
  final DateTime today;
  final Map<String, int> stripCaloriesByDayId;
  final double dailyGoal;
  final void Function(DateTime) onSelect;

  @override
  State<_WeekCalendarHeader> createState() => _WeekCalendarHeaderState();
}

class _WeekCalendarHeaderState extends State<_WeekCalendarHeader> {
  late final ScrollController _scroll;

  DateTime get _todayNorm =>
      DateTime(widget.today.year, widget.today.month, widget.today.day);

  DateTime get _selectedNorm => DateTime(
        widget.selected.year,
        widget.selected.month,
        widget.selected.day,
      );

  @override
  void initState() {
    super.initState();
    _scroll = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
  }

  @override
  void didUpdateWidget(covariant _WeekCalendarHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_sameDay(oldWidget.selected, widget.selected)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  DateTime _stripStart() {
    final earliest =
        _todayNorm.subtract(const Duration(days: _WeekCalendarHeader._stripLookbackDays));
    if (_selectedNorm.isBefore(earliest)) return _selectedNorm;
    return earliest;
  }

  int _selectedIndex(DateTime start) =>
      _selectedNorm.difference(start).inDays;

  void _scrollToSelected() {
    if (!_scroll.hasClients) return;
    final start = _stripStart();
    final i = _selectedIndex(start);
    final offset = (i * _WeekCalendarHeader._dayCellWidth)
        .clamp(0.0, _scroll.position.maxScrollExtent);
    _scroll.jumpTo(offset);
  }

  Future<void> _openCalendar() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedNorm.isAfter(_todayNorm) ? _todayNorm : _selectedNorm,
      firstDate: DateTime(_todayNorm.year - 2, 1, 1),
      lastDate: _todayNorm,
      helpText: context.l10n.datePickerHelp,
      cancelText: context.l10n.cancel,
      confirmText: context.l10n.done,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: ApriGoalColors.primary,
                  onPrimary: Colors.white,
                ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked == null) return;
    widget.onSelect(DateTime(picked.year, picked.month, picked.day));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final weekShort = [
      l10n.weekdayMon,
      l10n.weekdayTue,
      l10n.weekdayWed,
      l10n.weekdayThu,
      l10n.weekdayFri,
      l10n.weekdaySat,
      l10n.weekdaySun,
    ];
    final start = _stripStart();
    final totalDays = _todayNorm.difference(start).inDays + 1;
    final viewingPast = !_sameDay(_selectedNorm, _todayNorm);
    final monthLabel = DateFormat.yMMMM(
      Localizations.localeOf(context).toString(),
    ).format(_selectedNorm);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                monthLabel[0].toUpperCase() + monthLabel.substring(1),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: ApriGoalColors.textPrimary,
                ),
              ),
            ),
            Material(
              color: ApriGoalColors.surface,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _openCalendar,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        PhosphorIconsLight.calendarBlank,
                        size: 20,
                        color: ApriGoalColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${_selectedNorm.day}.${_selectedNorm.month}.',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: ApriGoalColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 76,
          child: ListView.builder(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            itemCount: totalDays,
            itemBuilder: (context, i) {
              final d = start.add(Duration(days: i));
              final dayNorm = DateTime(d.year, d.month, d.day);
              final isToday = _sameDay(d, widget.today);
              final isSel = _sameDay(d, widget.selected);
              final dayId = DashboardRepository.todayDocId(dayNorm);
              final dayKcal =
                  (widget.stripCaloriesByDayId[dayId] ?? 0).toDouble();
              final dotColor =
                  _getDayDotColor(dayKcal, widget.dailyGoal);
              final dayLabel = isToday
                  ? l10n.todayShort
                  : weekShort[d.weekday - 1];
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => widget.onSelect(dayNorm),
                  child: SizedBox(
                    width: 44,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dayLabel,
                          style: TextStyle(
                            fontSize: isToday ? 10 : 11,
                            fontWeight: FontWeight.w600,
                            color: isSel
                                ? ApriGoalColors.primary
                                : ApriGoalColors.textHint,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSel
                                ? _WeekCalendarHeader._dotGreen
                                : Colors.transparent,
                            border: isToday && !isSel
                                ? Border.all(
                                    color: _WeekCalendarHeader._dotGreen,
                                    width: 1.5,
                                  )
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              '${d.day}',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: isSel
                                    ? Colors.white
                                    : ApriGoalColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: dotColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (viewingPast) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => widget.onSelect(_todayNorm),
              style: TextButton.styleFrom(
                foregroundColor: ApriGoalColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                l10n.returnToToday,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CalorieRingRow extends StatelessWidget {
  const _CalorieRingRow({
    required this.consumed,
    required this.limit,
    required this.pct,
    required this.ringFraction,
    required this.activityKcal,
  });

  final int consumed;
  final int limit;
  final int pct;
  final double ringFraction;
  final int activityKcal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.restaurant_outlined,
                  color: ApriGoalColors.textSecondary, size: 22),
              const SizedBox(height: 4),
              Text(
                l10n.kcalValue('$consumed'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: ApriGoalColors.textPrimary,
                ),
              ),
              Text(
                l10n.consumptionLabel,
                style: const TextStyle(
                  fontSize: 12,
                  color: ApriGoalColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 168,
          height: 168,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: ringFraction,
                strokeWidth: 13,
                backgroundColor: const Color(0xFFE8E8E8),
                color: ApriGoalColors.primary,
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.kcalRing('$consumed', '$limit'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        height: 1.2,
                        color: ApriGoalColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$pct%',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        color: ApriGoalColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Icon(Icons.directions_run_outlined,
                  color: ApriGoalColors.textSecondary, size: 22),
              const SizedBox(height: 4),
              Text(
                l10n.kcalValue('$activityKcal'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: ApriGoalColors.textPrimary,
                ),
              ),
              Text(
                l10n.activityTitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: ApriGoalColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MacroRows extends StatelessWidget {
  const _MacroRows({
    required this.proteinsCur,
    required this.proteinsGoal,
    required this.fatsCur,
    required this.fatsGoal,
    required this.carbsCur,
    required this.carbsGoal,
  });

  final int proteinsCur;
  final int proteinsGoal;
  final int fatsCur;
  final int fatsGoal;
  final int carbsCur;
  final int carbsGoal;

  void _info(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        _oneMacro(
          context,
          label: l10n.macroProteinShort,
          cur: proteinsCur,
          goal: proteinsGoal,
          lineColor: _macroBarBlue,
          onInfo: () => _info(
            context,
            l10n.macroProteinTitle,
            l10n.macroProteinInfo,
          ),
        ),
        const SizedBox(height: 12),
        _oneMacro(
          context,
          label: l10n.macroFatShort,
          cur: fatsCur,
          goal: fatsGoal,
          lineColor: ApriGoalColors.accent,
          onInfo: () => _info(
            context,
            l10n.macroFatTitle,
            l10n.macroFatInfo,
          ),
        ),
        const SizedBox(height: 12),
        _oneMacro(
          context,
          label: l10n.macroCarbsShort,
          cur: carbsCur,
          goal: carbsGoal,
          lineColor: ApriGoalColors.primaryLight,
          onInfo: () => _info(
            context,
            l10n.macroCarbsTitle,
            l10n.macroCarbsInfo,
          ),
        ),
      ],
    );
  }

  Widget _oneMacro(
    BuildContext context, {
    required String label,
    required int cur,
    required int goal,
    required Color lineColor,
    required VoidCallback onInfo,
  }) {
    final g = goal <= 0 ? 1 : goal;
    final frac = (cur / g).clamp(0.0, 1.0);
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.macroRow(label, '$cur', '$goal'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: ApriGoalColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: frac,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFE8E8E8),
                  color: lineColor,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onInfo,
          icon: const Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: ApriGoalColors.textHint,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        ),
      ],
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.onAddFood,
    required this.onBarcode,
    required this.onCamera,
    required this.onApri,
  });

  final VoidCallback onAddFood;
  final VoidCallback onBarcode;
  final VoidCallback onCamera;
  final VoidCallback onApri;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _q(
          onTap: onAddFood,
          child: const Icon(Icons.add_rounded, size: 26),
          label: l10n.quickAdd,
        ),
        _q(
          onTap: onBarcode,
          child: const Icon(Icons.qr_code_scanner_rounded, size: 24),
          label: l10n.quickBarcode,
        ),
        _q(
          onTap: onCamera,
          child: const Text('📷', style: TextStyle(fontSize: 22)),
          label: l10n.quickPhoto,
        ),
        _q(
          onTap: onApri,
          child: const Icon(
            Icons.auto_awesome_rounded,
            size: 26,
            color: Color(0xFF2D5A27),
          ),
          label: l10n.quickApri,
        ),
      ],
    );
  }

  Widget _q({
    required VoidCallback onTap,
    required Widget child,
    required String label,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ApriGoalColors.divider),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: child,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: ApriGoalColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaterAccordion extends StatelessWidget {
  const _WaterAccordion({
    required this.percent,
    required this.ml,
    required this.goalFraction,
    required this.onAdd,
  });

  final int percent;
  final int ml;
  final double goalFraction;
  final void Function(int ml) onAdd;

  Future<void> _showCustomWaterDialog(BuildContext context) {
    final ctrl = TextEditingController();
    var unitIsMl = true;

    return showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            void submit() {
              final raw = ctrl.text.trim().replaceAll(',', '.');
              final parsed = double.tryParse(raw);
              if (parsed == null || parsed <= 0) return;
              final deltaMl =
                  unitIsMl ? parsed.round() : (parsed * 1000).round();
              if (deltaMl <= 0) return;
              Navigator.pop(ctx);
              onAdd(deltaMl);
            }

            final l10n = ctx.l10n;
            return AlertDialog(
              title: Text(l10n.addWaterTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: ctrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: l10n.quantity,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => submit(),
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(value: true, label: Text(l10n.unitMl)),
                      ButtonSegment(value: false, label: Text(l10n.unitL)),
                    ],
                    selected: {unitIsMl},
                    onSelectionChanged: (s) =>
                        setState(() => unitIsMl = s.first),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: ApriGoalColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(l10n.add),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(ctrl.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          title: Row(
            children: [
              const ApriIconBadge(icon: PhosphorIconsLight.drop),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.waterTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
              Text(
                l10n.waterProgress('$percent', '$ml'),
                style: const TextStyle(
                  fontSize: 12,
                  color: ApriGoalColors.textSecondary,
                ),
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: goalFraction.clamp(0.0, 1.0),
                      minHeight: 10,
                      backgroundColor: const Color(0xFFE8E8E8),
                      color: ApriGoalColors.primaryLight,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => onAdd(250),
                          child: Text(l10n.waterAdd250),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => onAdd(500),
                          child: Text(l10n.waterAdd500),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () => _showCustomWaterDialog(context),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(52, 48),
                          padding: EdgeInsets.zero,
                        ),
                        child: const Icon(Icons.add, size: 22),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
