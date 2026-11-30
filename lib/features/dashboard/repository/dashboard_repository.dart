import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n_codes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../../../l10n/meal_l10n.dart';
import '../../nutrition/models/recipe_item.dart';

class MacroTotals {
  const MacroTotals({
    required this.proteinsG,
    required this.fatsG,
    required this.carbsG,
  });
  final int proteinsG;
  final int fatsG;
  final int carbsG;
}

/// Один запис у прийомі їжі з Firestore.
class DashboardMealEntry {
  const DashboardMealEntry({
    required this.name,
    required this.calories,
    required this.proteinsG,
    required this.fatsG,
    required this.carbsG,
    required this.entryIndex,
    this.grams,
    this.fiberG,
  });

  final String name;
  final int calories;
  final int proteinsG;
  final int fatsG;
  final int carbsG;
  /// Індекс у масиві `entries` у документі прийому їжі (для видалення/редагування).
  final int entryIndex;
  /// Грами порції з журналу, якщо збережено.
  final int? grams;
  /// Грам клітковини за записом (якщо є поле в лозі).
  final double? fiberG;
}

/// Зведення по слоту (наприклад сніданок) для дашборду.
class DashboardMealSlot {
  const DashboardMealSlot({
    required this.slotId,
    required this.label,
    required this.emoji,
    required this.entries,
  });

  final String slotId;
  final String label;
  final String emoji;
  final List<DashboardMealEntry> entries;

  int get totalCalories =>
      entries.fold(0, (s, e) => s + e.calories);
  int get itemCount => entries.length;
}

class DashboardDaySnapshot {
  const DashboardDaySnapshot({
    required this.caloriesConsumed,
    required this.macros,
    required this.waterMl,
    required this.dailyCalories,
    required this.targetProteinG,
    required this.targetFatG,
    required this.targetCarbsG,
    required this.activityBurnEstimate,
    required this.mealSlots,
  });

  final int caloriesConsumed;
  final MacroTotals macros;
  final int waterMl;
  final int dailyCalories;
  final int targetProteinG;
  final int targetFatG;
  final int targetCarbsG;
  final int activityBurnEstimate;
  final List<DashboardMealSlot> mealSlots;
}

class DashboardRepository {
  DashboardRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  String _uid() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError(kUserNotAuthorizedCode);
    return uid;
  }

  static String todayDocId([DateTime? date]) {
    final d = date ?? DateTime.now();
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static DateTime _dateOnly(DateTime d) =>
      DateTime(d.year, d.month, d.day);

  Future<Map<String, dynamic>> getUserData() async {
    final uid = _uid();
    final snap = await _db.collection('users').doc(uid).get();
    return snap.data() ?? <String, dynamic>{};
  }

  static int readWaterMl(Map<String, dynamic>? data) {
    if (data == null) return 0;
    final mlField = data['waterMl'];
    if (mlField is num) return mlField.round();
    // Legacy: кількість «склянок» по 250 мл у полі water.
    final glasses = (data['water'] as num?)?.toInt() ?? 0;
    return glasses * 250;
  }

  Future<Map<String, dynamic>> getLogForDate(DateTime date) async {
    final uid = _uid();
    final docId = todayDocId(_dateOnly(date));
    final snap = await _db
        .collection('logs')
        .doc(uid)
        .collection('daily')
        .doc(docId)
        .get();
    final data = snap.data();
    return {
      'waterMl': readWaterMl(data),
    };
  }

  Future<Map<String, dynamic>> getTodayLog() async =>
      getLogForDate(DateTime.now());

  Future<int> getTotalCaloriesForDate(DateTime date) async {
    final uid = _uid();
    final docId = todayDocId(_dateOnly(date));
    final meals = await _db
        .collection('logs')
        .doc(uid)
        .collection('daily')
        .doc(docId)
        .collection('meals')
        .get();
    var sum = 0;
    for (final doc in meals.docs) {
      final raw = doc.data()['entries'];
      if (raw is! List) continue;
      for (final e in raw) {
        if (e is Map<String, dynamic>) {
          sum += (e['calories'] as num?)?.round() ?? 0;
        } else if (e is Map) {
          final m = Map<String, dynamic>.from(e.cast<String, dynamic>());
          sum += (m['calories'] as num?)?.round() ?? 0;
        }
      }
    }
    return sum;
  }

  Future<int> getTotalCaloriesToday() async =>
      getTotalCaloriesForDate(DateTime.now());

  /// Калорії за кожен день у списку (ключ — `todayDocId(day)`).
  Future<Map<String, int>> getTotalCaloriesForDates(
    List<DateTime> dates,
  ) async {
    final entries = await Future.wait(
      dates.map((d) async {
        final day = _dateOnly(d);
        final id = todayDocId(day);
        final kcal = await getTotalCaloriesForDate(day);
        return MapEntry(id, kcal);
      }),
    );
    return Map<String, int>.fromEntries(entries);
  }

  Future<MacroTotals> getMacrosForDate(DateTime date) async {
    final uid = _uid();
    final docId = todayDocId(_dateOnly(date));
    final meals = await _db
        .collection('logs')
        .doc(uid)
        .collection('daily')
        .doc(docId)
        .collection('meals')
        .get();
    var p = 0;
    var f = 0;
    var c = 0;
    for (final doc in meals.docs) {
      final raw = doc.data()['entries'];
      if (raw is! List) continue;
      for (final e in raw) {
        Map<String, dynamic>? m;
        if (e is Map<String, dynamic>) {
          m = e;
        } else if (e is Map) {
          m = Map<String, dynamic>.from(e.cast<String, dynamic>());
        }
        if (m == null) continue;
        p += (m['proteins'] as num?)?.round() ?? 0;
        f += (m['fats'] as num?)?.round() ?? 0;
        c += (m['carbs'] as num?)?.round() ?? 0;
      }
    }
    return MacroTotals(proteinsG: p, fatsG: f, carbsG: c);
  }

  Future<MacroTotals> getMacrosToday() async =>
      getMacrosForDate(DateTime.now());

  List<DashboardMealEntry> _parseEntries(
    Map<String, dynamic>? data,
    AppLocalizations l10n,
  ) {
    final raw = data?['entries'];
    if (raw is! List) return [];
    final out = <DashboardMealEntry>[];
    for (var i = 0; i < raw.length; i++) {
      final e = raw[i];
      Map<String, dynamic>? m;
      if (e is Map<String, dynamic>) {
        m = e;
      } else if (e is Map) {
        m = Map<String, dynamic>.from(e.cast<String, dynamic>());
      }
      if (m == null) continue;
      final name =
          (m['recipeName'] ?? m['title'] ?? l10n.defaultDishName).toString();
      final grams = (m['grams'] as num?)?.round();
      final fiberRaw = m['fiber'] ?? m['fibers'] ?? m['fibre'];
      final fiberG = fiberRaw is num ? fiberRaw.toDouble() : null;
      out.add(
        DashboardMealEntry(
          name: name,
          calories: (m['calories'] as num?)?.round() ?? 0,
          proteinsG: (m['proteins'] as num?)?.round() ?? 0,
          fatsG: (m['fats'] as num?)?.round() ?? 0,
          carbsG: (m['carbs'] as num?)?.round() ?? 0,
          entryIndex: i,
          grams: grams,
          fiberG: fiberG,
        ),
      );
    }
    return out;
  }

  Future<DashboardMealSlot> _slot(
    String id,
    String emoji,
    String label,
    DateTime date,
    AppLocalizations l10n,
  ) async {
    final uid = _uid();
    final docId = todayDocId(_dateOnly(date));
    final snap = await _db
        .collection('logs')
        .doc(uid)
        .collection('daily')
        .doc(docId)
        .collection('meals')
        .doc(id)
        .get();
    return DashboardMealSlot(
      slotId: id,
      label: label,
      emoji: emoji,
      entries: _parseEntries(snap.data(), l10n),
    );
  }

  /// Усі прийоми їжі окремо (як у щоденнику).
  Future<List<DashboardMealSlot>> getMealSlotsForDate(
    DateTime date, {
    required Locale locale,
  }) async {
    final l10n = l10nFor(locale);
    final breakfast = await _slot(
      MealTypes.breakfast,
      '🥣',
      l10n.mealLabel(MealTypes.breakfast),
      date,
      l10n,
    );
    final snack = await _slot(
      MealTypes.snack,
      '🥪',
      l10n.mealLabel(MealTypes.snack),
      date,
      l10n,
    );
    final lunch = await _slot(
      MealTypes.lunch,
      '🍽',
      l10n.mealLabel(MealTypes.lunch),
      date,
      l10n,
    );
    final snack2 = await _slot(
      MealTypes.snack2,
      '🥪',
      l10n.mealLabel(MealTypes.snack2),
      date,
      l10n,
    );
    final dinner = await _slot(
      MealTypes.dinner,
      '🍴',
      l10n.mealLabel(MealTypes.dinner),
      date,
      l10n,
    );
    final snack3 = await _slot(
      MealTypes.snack3,
      '🥪',
      l10n.mealLabel(MealTypes.snack3),
      date,
      l10n,
    );
    return [breakfast, snack, lunch, snack2, dinner, snack3];
  }

  Future<DashboardDaySnapshot> loadDay(
    DateTime date, {
    required Locale locale,
  }) async {
    final user = await getUserData();
    final d = _dateOnly(date);
    final kcal = await getTotalCaloriesForDate(d);
    final macros = await getMacrosForDate(d);
    final log = await getLogForDate(d);
    final dailyCalories = (user['dailyCalories'] as num?)?.round() ?? 2000;

    int tProt = (user['targetProteinG'] as num?)?.round() ?? 0;
    int tFat = (user['targetFatG'] as num?)?.round() ?? 0;
    int tCarb = (user['targetCarbsG'] as num?)?.round() ?? 0;
    if (tProt == 0 && tFat == 0 && tCarb == 0) {
      tProt = (dailyCalories * 0.30 / 4).round();
      tFat = (dailyCalories * 0.30 / 9).round();
      tCarb = (dailyCalories * 0.40 / 4).round();
    }

    final meals = await getMealSlotsForDate(d, locale: locale);
    final activity =
        (user['activityBurnEstimate'] as num?)?.round() ?? 220;

    return DashboardDaySnapshot(
      caloriesConsumed: kcal,
      macros: macros,
      waterMl: log['waterMl'] as int,
      dailyCalories: dailyCalories,
      targetProteinG: tProt,
      targetFatG: tFat,
      targetCarbsG: tCarb,
      activityBurnEstimate: activity,
      mealSlots: meals,
    );
  }

  Future<void> updateWaterMl(int ml) async =>
      updateWaterMlForDate(DateTime.now(), ml);

  Future<void> updateWaterMlForDate(DateTime date, int ml) async {
    final uid = _uid();
    final docId = todayDocId(_dateOnly(date));
    await _db
        .collection('logs')
        .doc(uid)
        .collection('daily')
        .doc(docId)
        .set(
          {
            'waterMl': ml,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
  }

  Future<void> addWaterMl(DateTime date, int deltaMl) async {
    if (deltaMl <= 0) return;
    final log = await getLogForDate(date);
    final current = log['waterMl'] as int;
    await updateWaterMlForDate(date, current + deltaMl);
  }

  /// Оцінка спалювання активності на день (ккал) у профілі користувача.
  Future<void> setActivityBurnEstimate(int kcal) async {
    final uid = _uid();
    await _db.collection('users').doc(uid).set(
      {
        'activityBurnEstimate': kcal,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
