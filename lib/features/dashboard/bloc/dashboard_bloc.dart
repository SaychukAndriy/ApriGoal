import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n_ext.dart';
import '../repository/dashboard_repository.dart';

sealed class DashboardEvent {}

final class DashboardLoadRequested extends DashboardEvent {
  /// Якщо задано — після завантаження обраний день у стані стане цим днем.
  DashboardLoadRequested({this.date, this.locale});
  final DateTime? date;
  final Locale? locale;
}

final class DashboardDateSelected extends DashboardEvent {
  DashboardDateSelected(this.date);
  final DateTime date;
}

final class DashboardWaterAddMl extends DashboardEvent {
  DashboardWaterAddMl(this.deltaMl);
  final int deltaMl;
}

class DashboardState {
  const DashboardState({
    this.loading = true,
    this.selectedDate,
    this.waterMl = 0,
    this.waterGoalMl = 2000,
    this.caloriesConsumed = 0,
    this.dailyCalories = 2000,
    this.stripCaloriesByDayId = const {},
    this.proteinsG = 0,
    this.fatsG = 0,
    this.carbsG = 0,
    this.targetProteinG = 0,
    this.targetFatG = 0,
    this.targetCarbsG = 0,
    this.displayName = '',
    this.activityBurnEstimate = 220,
    this.mealSlots = const <DashboardMealSlot>[],
  });

  final bool loading;
  final DateTime? selectedDate;
  final int waterMl;
  /// Ціль води, мл (8 склянок × 250 мл за замовчуванням).
  final int waterGoalMl;
  final int caloriesConsumed;
  final int dailyCalories;
  /// Калорії для горизонтального календаря: ключ — `DashboardRepository.todayDocId(day)`.
  final Map<String, int> stripCaloriesByDayId;
  final int proteinsG;
  final int fatsG;
  final int carbsG;
  final int targetProteinG;
  final int targetFatG;
  final int targetCarbsG;
  final String displayName;
  final int activityBurnEstimate;
  final List<DashboardMealSlot> mealSlots;

  double get waterGoalFraction {
    if (waterGoalMl <= 0) return 0;
    return (waterMl / waterGoalMl).clamp(0.0, 1.0);
  }

  int get waterPercentRounded => (waterGoalFraction * 100).round();

  DashboardState copyWith({
    bool? loading,
    DateTime? selectedDate,
    int? waterMl,
    int? waterGoalMl,
    int? caloriesConsumed,
    int? dailyCalories,
    Map<String, int>? stripCaloriesByDayId,
    int? proteinsG,
    int? fatsG,
    int? carbsG,
    int? targetProteinG,
    int? targetFatG,
    int? targetCarbsG,
    String? displayName,
    int? activityBurnEstimate,
    List<DashboardMealSlot>? mealSlots,
  }) {
    return DashboardState(
      loading: loading ?? this.loading,
      selectedDate: selectedDate ?? this.selectedDate,
      waterMl: waterMl ?? this.waterMl,
      waterGoalMl: waterGoalMl ?? this.waterGoalMl,
      caloriesConsumed: caloriesConsumed ?? this.caloriesConsumed,
      dailyCalories: dailyCalories ?? this.dailyCalories,
      stripCaloriesByDayId:
          stripCaloriesByDayId ?? this.stripCaloriesByDayId,
      proteinsG: proteinsG ?? this.proteinsG,
      fatsG: fatsG ?? this.fatsG,
      carbsG: carbsG ?? this.carbsG,
      targetProteinG: targetProteinG ?? this.targetProteinG,
      targetFatG: targetFatG ?? this.targetFatG,
      targetCarbsG: targetCarbsG ?? this.targetCarbsG,
      displayName: displayName ?? this.displayName,
      activityBurnEstimate:
          activityBurnEstimate ?? this.activityBurnEstimate,
      mealSlots: mealSlots ?? this.mealSlots,
    );
  }
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({required DashboardRepository repository})
      : _repository = repository,
        super(DashboardState(selectedDate: _day(DateTime.now()))) {
    on<DashboardLoadRequested>(_onLoad);
    on<DashboardDateSelected>(_onDate);
    on<DashboardWaterAddMl>(_onWaterMl);
  }

  final DashboardRepository _repository;
  Locale _locale = const Locale('uk');

  Future<void> _onLoad(
    DashboardLoadRequested event,
    Emitter<DashboardState> emit,
  ) async {
    if (event.locale != null) _locale = event.locale!;
    if (event.date != null) {
      final newDay = _day(event.date!);
      // Не показувати повноекранний loader при перезавантаженні того самого дня —
      // інакше дерево дашборду dispose-иться під час закриття sheet/dialog/IME і
      // можливі assert'и InheritedWidget / wrong build scope.
      final sameDayAlready =
          state.selectedDate != null && _day(state.selectedDate!) == newDay;
      emit(state.copyWith(
        selectedDate: newDay,
        loading: sameDayAlready ? false : true,
      ));
    }
    await _reload(emit);
  }

  Future<void> _onDate(
    DashboardDateSelected event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(
      selectedDate: _day(event.date),
      loading: true,
    ));
    await _reload(emit);
  }

  Future<void> _reload(Emitter<DashboardState> emit) async {
    final day = state.selectedDate ?? _day(DateTime.now());
    try {
      final user = await _repository.getUserData();
      final today = _day(DateTime.now());
      var stripStart = today.subtract(const Duration(days: 90));
      if (day.isBefore(stripStart)) stripStart = day;
      final stripLen = today.difference(stripStart).inDays + 1;
      final stripDays = List<DateTime>.generate(
        stripLen,
        (i) => stripStart.add(Duration(days: i)),
      );
      final stripCals =
          await _repository.getTotalCaloriesForDates(stripDays);
      final l10n = l10nFor(_locale);
      final snap = await _repository.loadDay(day, locale: _locale);
      final name = (user['displayName'] as String?)?.trim();
      final email = user['email'] as String?;
      final auth = FirebaseAuth.instance.currentUser;
      final resolvedDisplayName = (name != null && name.isNotEmpty)
          ? name
          : (auth?.displayName?.trim().isNotEmpty == true
              ? auth!.displayName!.trim()
              : (email ?? auth?.email ?? l10n.friendFallback));
      final goalMl = (user['waterGoalMl'] as num?)?.round() ?? 2000;
      emit(
        DashboardState(
          loading: false,
          selectedDate: day,
          waterMl: snap.waterMl,
          waterGoalMl: goalMl,
          caloriesConsumed: snap.caloriesConsumed,
          dailyCalories: snap.dailyCalories,
          stripCaloriesByDayId: stripCals,
          proteinsG: snap.macros.proteinsG,
          fatsG: snap.macros.fatsG,
          carbsG: snap.macros.carbsG,
          targetProteinG: snap.targetProteinG,
          targetFatG: snap.targetFatG,
          targetCarbsG: snap.targetCarbsG,
          displayName: resolvedDisplayName,
          activityBurnEstimate: snap.activityBurnEstimate,
          mealSlots: snap.mealSlots,
        ),
      );
    } catch (_) {
      emit(state.copyWith(loading: false));
    }
  }

  Future<void> _onWaterMl(
    DashboardWaterAddMl event,
    Emitter<DashboardState> emit,
  ) async {
    final day = state.selectedDate ?? _day(DateTime.now());
    try {
      await _repository.addWaterMl(day, event.deltaMl);
      final log = await _repository.getLogForDate(day);
      emit(state.copyWith(waterMl: log['waterMl'] as int));
    } catch (_) {}
  }
}
