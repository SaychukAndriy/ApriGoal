import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dashboard/repository/dashboard_repository.dart';
import '../repository/progress_repository.dart';
import 'progress_state.dart';

class ProgressCubit extends Cubit<ProgressState> {
  ProgressCubit({
    required ProgressRepository repository,
  })  : _repository = repository,
        super(ProgressInitial());

  final ProgressRepository _repository;

  ProgressLoaded? _cachedSnapshot;

  /// Завантажити дані з Firestore або повторно видати кеш.
  Future<void> loadData({bool forceReload = false}) async {
    if (!forceReload && _cachedSnapshot != null) {
      emit(_cachedSnapshot!);
      return;
    }
    if (forceReload) {
      _cachedSnapshot = null;
    }
    emit(ProgressLoading());
    try {
      const days = 90;
      final results = await Future.wait([
        _repository.loadProgressChartsData(days: days),
        _repository.getCaloriesHistoryDays(30),
        _repository.getWaterMlHistoryDays(days),
        _repository.getAvgDailyMacrosLast7Days(),
      ]);

      final charts = results[0]
          as ({
            List<WeightDayPoint> weightHistory,
            Map<String, List<MeasurementPoint>> measurementHistory,
            ProgressBodyProfile profile,
            int dailyKcal,
            int targetProteinG,
            int targetFatG,
            int targetCarbsG,
          });
      final cals = results[1] as List<CaloriesDayPoint>;
      final water = results[2] as List<WaterDayPoint>;
      final avgMacros = results[3] as MacroTotals;

      final loaded = ProgressLoaded(
        weightHistory: charts.weightHistory,
        caloriesHistory: cals,
        waterHistory: water,
        measurementHistory: charts.measurementHistory,
        profile: charts.profile,
        targetWeightKg: charts.profile.goalWeightKg,
        dailyKcalGoal: charts.dailyKcal,
        targetProteinG: charts.targetProteinG,
        targetFatG: charts.targetFatG,
        targetCarbsG: charts.targetCarbsG,
        avgMacros: avgMacros,
      );
      _cachedSnapshot = loaded;
      emit(loaded);
    } catch (e) {
      emit(ProgressError(e.toString()));
    }
  }

  Future<void> logWeight(double kg, DateTime date) async {
    try {
      await _repository.logWeight(kg, date);
      await loadData(forceReload: true);
    } catch (e) {
      emit(ProgressError(e.toString()));
    }
  }

  /// Повертає `true`, якщо збереження та оновлення даних пройшли успішно.
  Future<bool> saveBodyMeasurements({
    double? weightKg,
    double? chestCm,
    double? waistCm,
    double? hipsCm,
    double? neckCm,
    double? bicepsCm,
    double? calfCm,
  }) async {
    try {
      await _repository.saveBodyMeasurements(
        weightKg: weightKg,
        chestCm: chestCm,
        waistCm: waistCm,
        hipsCm: hipsCm,
        neckCm: neckCm,
        bicepsCm: bicepsCm,
        calfCm: calfCm,
      );
    } catch (_) {
      return false;
    }
    await loadData(forceReload: true);
    return state is ProgressLoaded;
  }
}
