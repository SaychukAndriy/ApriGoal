import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../bloc/progress_cubit.dart';
import '../bloc/progress_state.dart';
import '../repository/progress_repository.dart';

const Color _tabIndicator = Color(0xFF2D5A27);
const Color _accentGreen = Color(0xFF2D5A27);
const Color _accentOrange = Color(0xFFC8541A);
const Color _accentWater = Color(0xFF1E88E5);
const Color _surfaceBg = Color(0xFFFAFAF8);
const Color _badgeDone = Color(0xFFE8F5E0);
const Color _badgeInProgress = Color(0xFFFFF4D6);
const Color _badgeLocked = Color(0xFFF5F5F5);

const _measurementKeys = [
  'weight',
  'chest',
  'waist',
  'hips',
  'neck',
  'biceps',
  'calf',
];

const _periodKeys = ['7d', '30d', '90d', 'all'];

/// Підпис осі X для вимірювань / ваги (дд.мм).
String _formatDdMm(DateTime d) {
  final dd = d.day.toString().padLeft(2, '0');
  final mm = d.month.toString().padLeft(2, '0');
  return '$dd.$mm';
}

DateTime _dateOnlyUtc(DateTime d) => DateTime(d.year, d.month, d.day);

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (_) => ProgressCubit(
          repository: ProgressRepository(),
        ),
      child: const _ProgressView(),
    );
  }
}

class _ProgressView extends StatefulWidget {
  const _ProgressView();

  @override
  State<_ProgressView> createState() => _ProgressViewState();
}

class _ProgressViewState extends State<_ProgressView> {
  bool _measurementsExpanded = false;
  bool _blockProfileAutofill = false;
  String _selectedPeriod = '30d';
  String _selectedMeasurement = 'weight';

  late final TextEditingController _weightCtrl;
  late final TextEditingController _chestCtrl;
  late final TextEditingController _waistCtrl;
  late final TextEditingController _hipsCtrl;
  late final TextEditingController _neckCtrl;
  late final TextEditingController _bicepsCtrl;
  late final TextEditingController _calfCtrl;

  Object? _profileSeedKey;

  @override
  void initState() {
    super.initState();
    _weightCtrl = TextEditingController();
    _chestCtrl = TextEditingController();
    _waistCtrl = TextEditingController();
    _hipsCtrl = TextEditingController();
    _neckCtrl = TextEditingController();
    _bicepsCtrl = TextEditingController();
    _calfCtrl = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProgressCubit>().loadData();
    });
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _chestCtrl.dispose();
    _waistCtrl.dispose();
    _hipsCtrl.dispose();
    _neckCtrl.dispose();
    _bicepsCtrl.dispose();
    _calfCtrl.dispose();
    super.dispose();
  }

  int _periodCutoffDays(String p) {
    return switch (p) {
      '7d' => 7,
      '30d' => 30,
      '90d' => 90,
      _ => 9999,
    };
  }

  String _periodLabel(AppLocalizations l, String key) {
    return switch (key) {
      '7d' => l.period7d,
      '30d' => l.period30d,
      '90d' => l.period90d,
      _ => l.periodAll,
    };
  }

  String _measurementLabel(AppLocalizations l, String key) {
    return switch (key) {
      'weight' => l.weight,
      'chest' => l.chest,
      'waist' => l.waist,
      'hips' => l.hips,
      'neck' => l.neck,
      'biceps' => l.biceps,
      'calf' => l.calf,
      _ => key,
    };
  }

  List<String> _weekdayShort(AppLocalizations l) => [
        l.weekdayMon,
        l.weekdayTue,
        l.weekdayWed,
        l.weekdayThu,
        l.weekdayFri,
        l.weekdaySat,
        l.weekdaySun,
      ];

  List<WeightDayPoint> _filterWeights(List<WeightDayPoint> raw, String p) {
    final n = _periodCutoffDays(p);
    if (n > 400) return List.of(raw);
    final cutoff = _dateOnlyUtc(DateTime.now()).subtract(Duration(days: n - 1));
    return raw.where((e) => !e.date.isBefore(cutoff)).toList();
  }

  List<CaloriesDayPoint> _filterCals(List<CaloriesDayPoint> raw, String p) {
    final n = _periodCutoffDays(p);
    if (n > 400) return List.of(raw);
    final cutoff = _dateOnlyUtc(DateTime.now()).subtract(Duration(days: n - 1));
    return raw.where((e) => !e.date.isBefore(cutoff)).toList();
  }

  List<WaterDayPoint> _filterWater(List<WaterDayPoint> raw, String p) {
    final n = _periodCutoffDays(p);
    if (n > 400) return List.of(raw);
    final cutoff = _dateOnlyUtc(DateTime.now()).subtract(Duration(days: n - 1));
    return raw.where((e) => !e.date.isBefore(cutoff)).toList();
  }

  List<MeasurementPoint> _filterMeasurementPoints(List<MeasurementPoint> raw, String p) {
    final n = _periodCutoffDays(p);
    if (n > 400) return List.of(raw);
    final cutoff = _dateOnlyUtc(DateTime.now()).subtract(Duration(days: n - 1));
    return raw.where((e) => !e.date.isBefore(cutoff)).toList();
  }

  /// Одна точка на календарний день — останній запис за день (вага).
  List<WeightDayPoint> _dedupeWeightLastPerDay(List<WeightDayPoint> raw) {
    if (raw.isEmpty) return raw;
    final sorted = List<WeightDayPoint>.from(raw)
      ..sort((a, b) => a.date.compareTo(b.date));
    String dayKey(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final map = <String, WeightDayPoint>{};
    for (final e in sorted) {
      if (e.weight == null) continue;
      map[dayKey(e.date)] = e;
    }
    final out = map.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return out;
  }

  void _applyProfileToFields(ProgressBodyProfile p) {
    if (_blockProfileAutofill) return;
    final key = Object.hash(
      p.currentWeightKg,
      p.chestCm,
      p.waistCm,
      p.hipsCm,
      p.neckCm,
      p.bicepsCm,
      p.calfCm,
    );
    if (_profileSeedKey == key) return;
    _profileSeedKey = key;

    String txt(double? v) {
      if (v == null) return '';
      if ((v - v.round()).abs() < 1e-6) return v.round().toString();
      return v.toStringAsFixed(1);
    }

    _weightCtrl.text = txt(p.currentWeightKg);
    _chestCtrl.text = txt(p.chestCm);
    _waistCtrl.text = txt(p.waistCm);
    _hipsCtrl.text = txt(p.hipsCm);
    _neckCtrl.text = txt(p.neckCm);
    _bicepsCtrl.text = txt(p.bicepsCm);
    _calfCtrl.text = txt(p.calfCm);
  }

  double? _displayWeightKg(ProgressLoaded s) {
    final cw = s.profile.currentWeightKg;
    if (cw != null) return cw;
    for (var i = s.weightHistory.length - 1; i >= 0; i--) {
      final w = s.weightHistory[i].weight;
      if (w != null) return w;
    }
    return null;
  }

  String? _displayBmi(ProgressLoaded s) {
    final v = _bmiNumeric(s);
    if (v == null) return null;
    return v.toStringAsFixed(1);
  }

  double? _bmiNumeric(ProgressLoaded s) {
    final w = _displayWeightKg(s);
    final hm = s.profile.heightCm / 100.0;
    if (w == null || hm <= 0) return null;
    return w / (hm * hm);
  }

  String _bmiLabel(AppLocalizations l, double bmi) {
    if (bmi < 18.5) return l.bmiUnderweight;
    if (bmi < 25) return l.bmiNormal;
    if (bmi < 30) return l.bmiOverweight;
    return l.bmiObese;
  }

  Widget _bmiRow(AppLocalizations l, String range, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(l.bmiRangeRow(range, label), style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Future<void> _saveMeasurements(BuildContext context) async {
    double? parse(TextEditingController c) {
      final t = c.text.trim().replaceAll(',', '.');
      if (t.isEmpty) return null;
      return double.tryParse(t);
    }

    final ok = await context.read<ProgressCubit>().saveBodyMeasurements(
          weightKg: parse(_weightCtrl),
          chestCm: parse(_chestCtrl),
          waistCm: parse(_waistCtrl),
          hipsCm: parse(_hipsCtrl),
          neckCm: parse(_neckCtrl),
          bicepsCm: parse(_bicepsCtrl),
          calfCm: parse(_calfCtrl),
        );
    if (!context.mounted) return;
    final l10n = context.l10n;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white.withValues(alpha: 0.95)),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.saveMeasurementsFailed)),
            ],
          ),
          backgroundColor: Colors.red.shade700,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    setState(() {
      _weightCtrl.clear();
      _chestCtrl.clear();
      _waistCtrl.clear();
      _hipsCtrl.clear();
      _neckCtrl.clear();
      _bicepsCtrl.clear();
      _calfCtrl.clear();
      _measurementsExpanded = false;
      _blockProfileAutofill = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white.withValues(alpha: 0.95)),
            const SizedBox(width: 8),
            Text(l10n.parametersUpdated),
          ],
        ),
        backgroundColor: _accentGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _summaryItem(String label, String value, Color valueColor) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _measurementField(String label, String unit, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _accentGreen, width: 2),
        ),
        labelStyle: const TextStyle(fontSize: 13),
      ),
    );
  }

  Widget _buildMeasurementChart(ProgressLoaded s, AppLocalizations l10n) {
    final type = _selectedMeasurement;
    final raw = s.measurementHistory[type] ?? [];
    final data = _filterMeasurementPoints(raw, _selectedPeriod);

    if (data.isEmpty) {
      return SizedBox(
        height: 120,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.show_chart, color: Colors.grey[300], size: 40),
              const SizedBox(height: 8),
              Text(l10n.notEnoughData, style: TextStyle(color: Colors.grey[400])),
              Text(
                l10n.addMeasurementRecords,
                style: TextStyle(color: Colors.grey[400], fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    final latest = data.last;
    final unit = type == 'weight' ? l10n.unitKg : l10n.unitCm;
    final spots = List.generate(
      data.length,
      (i) => FlSpot(i.toDouble(), data[i].value),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${latest.value.toStringAsFixed(1)} $unit',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: _accentOrange,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 150,
          child: LineChart(
            _lineChartTheme(
              spots: spots,
              lineColor: _accentOrange,
              bottomTitle: (i) =>
                  i < data.length ? _formatDdMm(data[i].date) : '',
            ),
          ),
        ),
        if (data.length == 1) ...[
          const SizedBox(height: 8),
          Text(
            l10n.addMoreDaysForTrend,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ],
    );
  }

  Widget _periodSelector(AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: _periodKeys.map((p) {
        final selected = _selectedPeriod == p;
        return GestureDetector(
          onTap: () => setState(() => _selectedPeriod = p),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? _accentGreen : Colors.grey[100],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _periodLabel(l10n, p),
              style: TextStyle(
                color: selected ? Colors.white : Colors.grey[600],
                fontSize: 13,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _chartCard({
    required AppLocalizations l10n,
    required String title,
    required String unit,
    required List<FlSpot> spots,
    required Color color,
    required LineChartData chartData,
  }) {
    final latest = spots.isEmpty ? null : spots.last.y;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          if (latest != null)
            Text(
              '${latest.toStringAsFixed(1)} $unit',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: spots.isEmpty
                ? Center(
                    child: Text(
                      l10n.notEnoughChartData,
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  )
                : LineChart(chartData),
          ),
        ],
      ),
    );
  }

  LineChartData _lineChartTheme({
    required List<FlSpot> spots,
    required Color lineColor,
    String Function(int index)? bottomTitle,
  }) {
    if (spots.isEmpty) {
      return LineChartData(lineBarsData: []);
    }
    final ys = spots.map((e) => e.y).toList();
    final minY = ys.reduce(math.min);
    final maxY = ys.reduce(math.max);
    final pad = math.max((maxY - minY) * 0.15, 1.0);
    final double minX;
    final double maxX;
    if (spots.length == 1) {
      final x = spots.first.x;
      minX = x - 1;
      maxX = x + 1;
    } else {
      minX = 0;
      maxX = (spots.length - 1).toDouble();
    }
    return LineChartData(
      minX: minX,
      maxX: maxX,
      minY: math.max(0.0, minY - pad),
      maxY: maxY + pad,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: ((maxY + pad) - math.max(0.0, minY - pad)) / 4,
        getDrawingHorizontalLine: (_) => FlLine(
          color: ApriGoalColors.divider.withValues(alpha: 0.55),
          strokeWidth: 1,
        ),
      ),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 22,
            interval: 1,
            getTitlesWidget: (v, meta) {
              final i = v.round();
              if (i < 0 || i >= spots.length) return const SizedBox.shrink();
              final step = spots.length > 8 ? (spots.length / 4).ceil().clamp(1, 99) : 1;
              if (spots.length > 8 && i % step != 0 && i != spots.length - 1) {
                return const SizedBox.shrink();
              }
              final t = bottomTitle?.call(i) ?? '';
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(t, style: const TextStyle(fontSize: 9)),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 36,
            getTitlesWidget: (v, m) => Text(
              v.round().toString(),
              style: const TextStyle(fontSize: 9),
            ),
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: ApriGoalColors.divider),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: spots.length >= 2,
          color: lineColor,
          barWidth: 2.5,
          dotData: FlDotData(
            show: true,
            getDotPainter: (s0, p, b, i) => FlDotCirclePainter(
              radius: 3.5,
              color: lineColor,
              strokeWidth: 1.5,
              strokeColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProgressCubit, ProgressState>(
      listenWhen: (p, c) =>
          (p is! ProgressLoading && c is ProgressLoading),
      listener: (context, state) {
        if (state is ProgressLoading) {
          _profileSeedKey = null;
        }
      },
      builder: (context, state) {
        final l10n = context.l10n;
        if (state is ProgressError) {
          return Scaffold(
            backgroundColor: _surfaceBg,
            appBar: AppBar(title: Text(l10n.myProgress)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () =>
                          context.read<ProgressCubit>().loadData(forceReload: true),
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        if (state is! ProgressLoaded) {
          return Scaffold(
            backgroundColor: _surfaceBg,
            appBar: AppBar(title: Text(l10n.myProgress)),
            body: const Center(
              child: CircularProgressIndicator(color: ApriGoalColors.primary),
            ),
          );
        }

        final s = state;
        final weekdays = _weekdayShort(l10n);
        _applyProfileToFields(s.profile);

        final wCur = _displayWeightKg(s);
        final hCm = s.profile.heightCm.round();
        final bmi = _displayBmi(s);
        final goalW = s.profile.goalWeightKg;

        final wHistRaw = _filterWeights(s.weightHistory, _selectedPeriod);
        final wHist = _dedupeWeightLastPerDay(wHistRaw);
        final weightPts = <WeightDayPoint>[
          for (final e in wHist)
            if (e.weight != null) e,
        ];
        final weightSpots = List.generate(
          weightPts.length,
          (i) => FlSpot(i.toDouble(), weightPts[i].weight!),
        );

        final cHist = _filterCals(s.caloriesHistory, _selectedPeriod);
        final calSpots = List.generate(
          cHist.length,
          (i) => FlSpot(i.toDouble(), cHist[i].calories.toDouble()),
        );

        final waterHist = _filterWater(s.waterHistory, _selectedPeriod);
        final waterSpots = List.generate(
          waterHist.length,
          (i) => FlSpot(i.toDouble(), waterHist[i].ml.toDouble()),
        );

        final bmiVal = _bmiNumeric(s);

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            backgroundColor: _surfaceBg,
            appBar: AppBar(
              title: Text(l10n.myProgress),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(48),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    indicatorColor: _tabIndicator,
                    indicatorWeight: 3,
                    labelColor: ApriGoalColors.textPrimary,
                    unselectedLabelColor: ApriGoalColors.textSecondary,
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    tabs: [
                      Tab(text: l10n.statisticsTab),
                      Tab(text: l10n.badgesTab),
                    ],
                  ),
                ),
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => _openLogBottomSheet(),
              backgroundColor: ApriGoalColors.primary,
              foregroundColor: Colors.white,
              child: const Text('📏', style: TextStyle(fontSize: 22)),
            ),
            body: TabBarView(
              children: [
                RefreshIndicator(
                  color: ApriGoalColors.primary,
                  onRefresh: () async {
                    await context.read<ProgressCubit>().loadData(forceReload: true);
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          margin: const EdgeInsets.all(16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2D5A27), Color(0xFF4CAF50)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.myMetrics,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _summaryItem(
                                    l10n.weight,
                                    wCur != null
                                        ? l10n.weightValue(wCur.toStringAsFixed(1))
                                        : '—',
                                    Colors.white,
                                  ),
                                  _summaryItem(
                                    l10n.height,
                                    l10n.heightValue('$hCm'),
                                    Colors.white,
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            showDialog<void>(
                                              context: context,
                                              builder: (dialogContext) => AlertDialog(
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(16),
                                                ),
                                                title: Text(l10n.bmiDialogTitle),
                                                content: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(l10n.bmiFormula),
                                                    const SizedBox(height: 12),
                                                    _bmiRow(l10n, '< 18.5', l10n.bmiUnderweight, Colors.blue),
                                                    _bmiRow(l10n, '18.5–24.9', l10n.bmiNormal, _accentGreen),
                                                    _bmiRow(l10n, '25–29.9', l10n.bmiOverweight, Colors.orange),
                                                    _bmiRow(l10n, '≥ 30', l10n.bmiObese, Colors.red),
                                                    if (bmiVal != null) ...[
                                                      const SizedBox(height: 12),
                                                      Text(
                                                        l10n.yourBmi(
                                                          bmiVal.toStringAsFixed(1),
                                                          _bmiLabel(l10n, bmiVal),
                                                        ),
                                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () => Navigator.pop(dialogContext),
                                                    child: Text(
                                                      l10n.gotIt,
                                                      style: const TextStyle(color: _accentGreen),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                          child: Row(
                                            children: [
                                              Text(
                                                l10n.bmi,
                                                style: TextStyle(
                                                  color: Colors.white.withValues(alpha: 0.85),
                                                  fontSize: 11,
                                                ),
                                              ),
                                              const SizedBox(width: 2),
                                              Icon(
                                                Icons.info_outline,
                                                color: Colors.white.withValues(alpha: 0.65),
                                                size: 14,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          bmi ?? '—',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _summaryItem(
                                    l10n.goal,
                                    goalW != null
                                        ? l10n.weightValue(goalW.toStringAsFixed(1))
                                        : '—',
                                    Colors.white.withValues(alpha: 0.9),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: _accentGreen.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.straighten,
                                      color: _accentGreen, size: 20),
                                ),
                                title: Text(
                                  l10n.bodyMeasurements,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(l10n.tapToUpdate),
                                trailing: Icon(
                                  _measurementsExpanded ? Icons.expand_less : Icons.expand_more,
                                  color: _accentGreen,
                                ),
                                onTap: () =>
                                    setState(() => _measurementsExpanded = !_measurementsExpanded),
                              ),
                              if (_measurementsExpanded) ...[
                                Divider(height: 1, color: Colors.grey[200]),
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      _measurementField(l10n.weight, l10n.unitKg, _weightCtrl),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(child: _measurementField(l10n.chest, l10n.unitCm, _chestCtrl)),
                                          const SizedBox(width: 8),
                                          Expanded(child: _measurementField(l10n.waist, l10n.unitCm, _waistCtrl)),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(child: _measurementField(l10n.hips, l10n.unitCm, _hipsCtrl)),
                                          const SizedBox(width: 8),
                                          Expanded(child: _measurementField(l10n.neck, l10n.unitCm, _neckCtrl)),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(child: _measurementField(l10n.biceps, l10n.unitCm, _bicepsCtrl)),
                                          const SizedBox(width: 8),
                                          Expanded(child: _measurementField(l10n.calf, l10n.unitCm, _calfCtrl)),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          onPressed: () => _saveMeasurements(context),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: _accentGreen,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            padding: const EdgeInsets.symmetric(vertical: 14),
                                          ),
                                          child: Text(
                                            l10n.saveMeasurements,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        _periodSelector(l10n),
                        const SizedBox(height: 16),
                        // Графік лінії показує динаміку між різними ДНЯМИ.
                        // Якщо всі записи в 1 день — буде лише одна точка, це нормально.
                        // Динаміка з'явиться коли будуть записи в різні дні.
                        _chartCard(
                          l10n: l10n,
                          title: l10n.weight,
                          unit: l10n.unitKg,
                          spots: weightSpots,
                          color: _accentOrange,
                          chartData: _lineChartTheme(
                            spots: weightSpots,
                            lineColor: _accentOrange,
                            bottomTitle: (i) => i < weightPts.length
                                ? _formatDdMm(weightPts[i].date)
                                : '',
                          ),
                        ),
                        _chartCard(
                          l10n: l10n,
                          title: l10n.caloriesChart,
                          unit: l10n.kcalShort,
                          spots: calSpots,
                          color: _accentGreen,
                          chartData: _lineChartTheme(
                            spots: calSpots,
                            lineColor: _accentGreen,
                            bottomTitle: (i) =>
                                i < cHist.length ? weekdays[cHist[i].date.weekday - 1] : '',
                          ),
                        ),
                        _chartCard(
                          l10n: l10n,
                          title: l10n.waterChart,
                          unit: l10n.unitMl,
                          spots: waterSpots,
                          color: _accentWater,
                          chartData: _lineChartTheme(
                            spots: waterSpots,
                            lineColor: _accentWater,
                            bottomTitle: (i) =>
                                i < waterHist.length ? weekdays[waterHist[i].date.weekday - 1] : '',
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                                child: Text(
                                  l10n.measurementsSection,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Row(
                                  children: _measurementKeys.map((key) {
                                    final selected = _selectedMeasurement == key;
                                    final label = _measurementLabel(l10n, key);
                                    return GestureDetector(
                                      onTap: () => setState(() => _selectedMeasurement = key),
                                      child: Container(
                                        margin: const EdgeInsets.only(right: 8),
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: selected ? _accentGreen : Colors.grey[100],
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          label,
                                          style: TextStyle(
                                            color: selected ? Colors.white : Colors.grey[700],
                                            fontSize: 13,
                                            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: _buildMeasurementChart(s, l10n),
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _badgesTab(l10n),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _badgesTab(AppLocalizations l10n) {
    return GridView.count(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.05,
      children: [
        _BadgeCard(
          emoji: '🏆',
          title: l10n.badgeFirstEntry,
          subtitle: l10n.badgeDone,
          style: _BadgeStyle.done,
        ),
        _BadgeCard(
          emoji: '🔥',
          title: l10n.badge7DayStreak,
          subtitle: l10n.badgeInProgress,
          style: _BadgeStyle.inProgress,
        ),
        _BadgeCard(
          emoji: '💧',
          title: l10n.badgeWaterBalance,
          subtitle: l10n.badgeDone,
          style: _BadgeStyle.done,
        ),
        _BadgeCard(
          emoji: '⚖️',
          title: l10n.badgeFirstKilogram,
          subtitle: l10n.badgeLocked,
          style: _BadgeStyle.locked,
        ),
      ],
    );
  }

  Future<void> _showLogWeightDialog() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 3)),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;

    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final dlgL10n = ctx.l10n;
        return AlertDialog(
          title: Text(dlgL10n.weightKgTitle),
          content: TextField(
            controller: c,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: dlgL10n.weightExample,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(dlgL10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(dlgL10n.save),
            ),
          ],
        );
      },
    );
    if (!mounted) {
      c.dispose();
      return;
    }
    final v = double.tryParse(c.text.replaceAll(',', '.'));
    c.dispose();
    if (ok != true || v == null) return;
    if (!mounted) return;
    await context.read<ProgressCubit>().logWeight(v, date);
    if (!mounted) return;
  }

  Future<void> _openLogBottomSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final l10n = ctx.l10n;
        return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.logParameters,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.monitor_weight_outlined),
                title: Text(l10n.logWeight),
                subtitle: Text(l10n.logWeightManual),
                onTap: () {
                  Navigator.pop(ctx);
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    _showLogWeightDialog();
                  });
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: Text(l10n.logViaApri),
                subtitle: Text(l10n.logViaApriSubtitle),
                onTap: () {
                  Navigator.pop(ctx);
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    context.push('/vision');
                  });
                },
              ),
            ],
          ),
        ),
      );
      },
    );
    if (!mounted) return;
  }
}

enum _BadgeStyle { done, inProgress, locked }

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.style,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final _BadgeStyle style;

  Color get _bg {
    switch (style) {
      case _BadgeStyle.done:
        return _badgeDone;
      case _BadgeStyle.inProgress:
        return _badgeInProgress;
      case _BadgeStyle.locked:
        return _badgeLocked;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _bg,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: style == _BadgeStyle.locked
                    ? ApriGoalColors.textHint
                    : ApriGoalColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
