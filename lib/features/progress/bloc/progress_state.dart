import '../../dashboard/repository/dashboard_repository.dart';
import '../repository/progress_repository.dart';

sealed class ProgressState {}

final class ProgressInitial extends ProgressState {}

final class ProgressLoading extends ProgressState {}

final class ProgressLoaded extends ProgressState {
  ProgressLoaded({
    required this.weightHistory,
    required this.caloriesHistory,
    required this.waterHistory,
    required this.measurementHistory,
    required this.profile,
    required this.targetWeightKg,
    required this.dailyKcalGoal,
    required this.targetProteinG,
    required this.targetFatG,
    required this.targetCarbsG,
    required this.avgMacros,
  });

  final List<WeightDayPoint> weightHistory;
  final List<CaloriesDayPoint> caloriesHistory;
  final List<WaterDayPoint> waterHistory;
  /// Ключі типу `weight`, `chest`, `waist` тощо (як у Firestore).
  final Map<String, List<MeasurementPoint>> measurementHistory;
  final ProgressBodyProfile profile;
  final double? targetWeightKg;
  final int dailyKcalGoal;
  final int targetProteinG;
  final int targetFatG;
  final int targetCarbsG;
  final MacroTotals avgMacros;
}

final class ProgressError extends ProgressState {
  ProgressError(this.message);
  final String message;
}
