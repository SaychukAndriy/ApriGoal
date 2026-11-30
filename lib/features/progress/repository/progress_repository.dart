import 'dart:developer' as developer;
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/l10n_codes.dart';
import '../../dashboard/repository/dashboard_repository.dart';

/// Один день у часовому ряду; [weight] відсутній, якщо запису не було.
class WeightDayPoint {
  WeightDayPoint({required this.date, this.weight});
  final DateTime date;
  final double? weight;
}

class CaloriesDayPoint {
  CaloriesDayPoint({required this.date, required this.calories});
  final DateTime date;
  final int calories;
}

class WaterDayPoint {
  WaterDayPoint({required this.date, required this.ml});
  final DateTime date;
  final int ml;
}

/// Точка часового ряду з колекції measurements (або зведена вага).
class MeasurementPoint {
  MeasurementPoint({required this.date, required this.value});
  final DateTime date;
  final double value;
}

/// Знімок профілю для екрана прогресу (вага, зріст, обхвати).
class ProgressBodyProfile {
  const ProgressBodyProfile({
    required this.heightCm,
    this.currentWeightKg,
    this.goalWeightKg,
    this.chestCm,
    this.waistCm,
    this.hipsCm,
    this.neckCm,
    this.bicepsCm,
    this.calfCm,
  });

  final double heightCm;
  final double? currentWeightKg;
  final double? goalWeightKg;
  final double? chestCm;
  final double? waistCm;
  final double? hipsCm;
  final double? neckCm;
  final double? bicepsCm;
  final double? calfCm;
}

class ProgressRepository {
  ProgressRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const GetOptions _serverAndCache =
      GetOptions(source: Source.serverAndCache);
  static const Duration _fireTimeout = Duration(seconds: 8);

  Future<DocumentSnapshot<Map<String, dynamic>>?> _timedDoc(
    DocumentReference<Map<String, dynamic>> ref,
  ) async {
    try {
      return await ref.get(_serverAndCache).timeout(_fireTimeout);
    } catch (e, st) {
      developer.log(
        'Firestore doc get failed',
        name: 'ProgressRepository',
        error: e,
        stackTrace: st,
      );
      return null;
    }
  }

  Future<QuerySnapshot<Map<String, dynamic>>?> _timedQuery(
    Query<Map<String, dynamic>> query,
  ) async {
    try {
      return await query.get(_serverAndCache).timeout(_fireTimeout);
    } catch (e, st) {
      developer.log(
        'Firestore query failed',
        name: 'ProgressRepository',
        error: e,
        stackTrace: st,
      );
      return null;
    }
  }

  String _uid() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError(kUserNotAuthorizedCode);
    return uid;
  }

  static DateTime _dateOnly(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);

  static DateTime _tsOrDay(Timestamp? ts, DateTime day) =>
      ts?.toDate() ?? DateTime(day.year, day.month, day.day, 12);

  /// Останній запис за день виграє (важливо для weightLogs з кількома add()).
  static void _putWeightForDay(
    Map<DateTime, ({double weight, DateTime at})> byDay,
    DateTime day,
    double weight, {
    required DateTime at,
  }) {
    if (weight <= 0) return;
    final d = _dateOnly(day);
    final prev = byDay[d];
    if (prev == null || !at.isBefore(prev.at)) {
      byDay[d] = (weight: weight, at: at);
    }
  }

  /// Числа з Firestore можуть бути int/double або legacy string.
  static double? _asFirestoreDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) {
      return double.tryParse(v.trim().replaceAll(',', '.'));
    }
    return null;
  }

  static double? _firstPositiveKg(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final x = _asFirestoreDouble(map[k]);
      if (x != null && x > 15 && x < 400) return x;
    }
    return null;
  }

  static double _heightCmFromUser(Map<String, dynamic> u) {
    final h = _firstPositiveKg(u, ['heightCm', 'height']);
    if (h != null && h >= 80 && h < 280) return h;
    return 170;
  }

  ({
    ProgressBodyProfile profile,
    int dailyKcal,
    int targetProteinG,
    int targetFatG,
    int targetCarbsG,
  }) _userProfileAndTargets(Map<String, dynamic> u) {
    final profile = ProgressBodyProfile(
      heightCm: ProgressRepository._heightCmFromUser(u),
      currentWeightKg: _firstPositiveKg(u, [
        'currentWeight',
        'weightKg',
        'weight',
      ]),
      goalWeightKg: _firstPositiveKg(u, [
        'targetWeightKg',
        'targetWeight',
        'goalWeightKg',
        'goalWeight',
      ]),
      chestCm: (u['chestCm'] as num?)?.toDouble(),
      waistCm: (u['waistCm'] as num?)?.toDouble(),
      hipsCm: (u['hipsCm'] as num?)?.toDouble(),
      neckCm: (u['neckCm'] as num?)?.toDouble(),
      bicepsCm: (u['bicepsCm'] as num?)?.toDouble(),
      calfCm: (u['calfCm'] as num?)?.toDouble(),
    );
    final kcal = (u['dailyCalories'] as num?)?.round() ?? 2000;
    var tp = (u['targetProteinG'] as num?)?.round() ?? 0;
    var tf = (u['targetFatG'] as num?)?.round() ?? 0;
    var tc = (u['targetCarbsG'] as num?)?.round() ?? 0;
    if (tp == 0 && tf == 0 && tc == 0) {
      tp = (kcal * 0.30 / 4).round();
      tf = (kcal * 0.30 / 9).round();
      tc = (kcal * 0.40 / 4).round();
    }
    return (
      profile: profile,
      dailyKcal: kcal,
      targetProteinG: tp,
      targetFatG: tf,
      targetCarbsG: tc,
    );
  }

  /// Денний ряд ваги + карта вимірів; один запит до `measurements`, решта джерел — паралельно.
  Future<
      ({
        List<WeightDayPoint> weightHistory,
        Map<String, List<MeasurementPoint>> measurementHistory,
        ProgressBodyProfile profile,
        int dailyKcal,
        int targetProteinG,
        int targetFatG,
        int targetCarbsG,
      })> loadProgressChartsData({int days = 90}) async {
    final uid = _uid();
    final today = _dateOnly(DateTime.now());
    final start = today.subtract(Duration(days: days - 1));

    final dates = List.generate(
      days,
      (i) => today.subtract(Duration(days: days - 1 - i)),
    );

    // Окремо й першим — документ користувача, щоб не втрачати через timeout у шухляді з ~90 weight_log get().
    final userSnap = await _timedDoc(_db.collection('users').doc(uid));
    final profileMap = userSnap?.data() ?? {};

    final weightLogFutures = dates
        .map(
          (d) => _timedDoc(
            _db
                .collection('users')
                .doc(uid)
                .collection('weight_log')
                .doc(DashboardRepository.todayDocId(d)),
          ),
        )
        .toList();

    final batch = await Future.wait<Object?>([
      Future.wait(weightLogFutures),
      _timedQuery(
        _db.collection('users').doc(uid).collection('weightLogs').limit(500),
      ),
      _timedQuery(
        _db
            .collection('users')
            .doc(uid)
            .collection('measurements')
            .orderBy('recordedAt', descending: true)
            .limit(400),
      ),
    ]);

    final logSnaps = batch[0] as List<DocumentSnapshot<Map<String, dynamic>>?>;
    final weightLogsSnap = batch[1] as QuerySnapshot<Map<String, dynamic>>?;
    final measurementsSnap = batch[2] as QuerySnapshot<Map<String, dynamic>>?;

    final byDay = <DateTime, ({double weight, DateTime at})>{};

    for (var i = 0; i < days; i++) {
      final snap = logSnaps[i];
      final day = _dateOnly(dates[i]);
      if (snap != null && snap.exists) {
        final data = snap.data();
        final w = (data?['weight'] as num?)?.toDouble();
        if (w != null && w > 0) {
          _putWeightForDay(
            byDay,
            day,
            w,
            at: _tsOrDay(
              data?['updatedAt'] as Timestamp?,
              day,
            ),
          );
        }
      }
    }

    if (weightLogsSnap != null) {
      for (final doc in weightLogsSnap.docs) {
        final data = doc.data();
        DateTime? day;
        final ts = data['date'];
        if (ts is Timestamp) day = _dateOnly(ts.toDate());
        day ??= () {
          final x = data['recordedAt'];
          if (x is Timestamp) return _dateOnly(x.toDate());
          return null;
        }();
        if (day == null || day.isBefore(start)) continue;
        final w = (data['weight'] as num?)?.toDouble() ??
            (data['value'] as num?)?.toDouble();
        if (w != null && w > 0) {
          final at = data['recordedAt'] is Timestamp
              ? (data['recordedAt'] as Timestamp).toDate()
              : _tsOrDay(data['date'] as Timestamp?, day);
          _putWeightForDay(byDay, day, w, at: at);
        }
      }
    }

    final nonWeight = <String, List<MeasurementPoint>>{};
    if (measurementsSnap != null) {
      for (final doc in measurementsSnap.docs) {
        final data = doc.data();
        final type = data['type']?.toString() ?? '';
        final ts = data['recordedAt'];
        if (ts is! Timestamp) continue;
        final dt = ts.toDate();
        final day = _dateOnly(dt);
        if (day.isBefore(start)) continue;
        if (type == 'weight') {
          final w = (data['value'] as num?)?.toDouble();
          if (w != null && w > 0) {
            _putWeightForDay(byDay, day, w, at: dt);
          }
        } else if (type.isNotEmpty) {
          final value = (data['value'] as num?)?.toDouble() ?? 0;
          if (value > 0) {
            nonWeight
                .putIfAbsent(type, () => [])
                .add(MeasurementPoint(date: dt, value: value));
          }
        }
      }
    }

    final profileCurrent = _firstPositiveKg(profileMap, [
      'currentWeight',
      'weightKg',
      'weight',
    ]);
    if (profileCurrent != null &&
        profileCurrent > 20 &&
        profileCurrent < 400) {
      // Профіль оновлюється при «Зберегти виміри» — синхронізуємо графік на сьогодні.
      _putWeightForDay(
        byDay,
        today,
        profileCurrent,
        at: DateTime.now(),
      );
    } else if (profileMap.isNotEmpty) {
      final onboardWeight = _firstPositiveKg(profileMap, [
        'initialWeight',
      ]);
      DateTime? anchor;
      final ca = profileMap['createdAt'];
      if (ca is Timestamp) anchor = ca.toDate();
      anchor ??= () {
        final r = profileMap['registeredAt'];
        if (r is Timestamp) return r.toDate();
        return null;
      }();
      final entryDay = anchor != null ? _dateOnly(anchor) : today;
      if (onboardWeight != null &&
          onboardWeight > 20 &&
          onboardWeight < 400 &&
          !entryDay.isBefore(start) &&
          !byDay.containsKey(entryDay)) {
        _putWeightForDay(
          byDay,
          entryDay,
          onboardWeight,
          at: anchor ?? DateTime(entryDay.year, entryDay.month, entryDay.day, 12),
        );
      }
    }

    final weightHistory = dates
        .map(
          (d) => WeightDayPoint(
            date: _dateOnly(d),
            weight: byDay[_dateOnly(d)]?.weight,
          ),
        )
        .toList();

    for (final list in nonWeight.values) {
      list.sort((a, b) => a.date.compareTo(b.date));
    }

    final measurementHistory = Map<String, List<MeasurementPoint>>.from(nonWeight);
    measurementHistory['weight'] = [
      for (final e in weightHistory)
        if (e.weight != null && !_dateOnly(e.date).isBefore(start))
          MeasurementPoint(date: e.date, value: e.weight!),
    ];

    final pt = _userProfileAndTargets(profileMap);

    return (
      weightHistory: weightHistory,
      measurementHistory: measurementHistory,
      profile: pt.profile,
      dailyKcal: pt.dailyKcal,
      targetProteinG: pt.targetProteinG,
      targetFatG: pt.targetFatG,
      targetCarbsG: pt.targetCarbsG,
    );
  }

  Future<List<WeightDayPoint>> getWeightHistory({int days = 90}) async {
    final r = await loadProgressChartsData(days: days);
    return r.weightHistory;
  }

  Future<List<CaloriesDayPoint>> getCaloriesHistoryDays(int days) async {
    final uid = _uid();
    final today = _dateOnly(DateTime.now());
    final actualDays = days.clamp(1, 30);

    final dates = <DateTime>[];
    final dayIds = <String>[];
    for (var i = 0; i < actualDays; i++) {
      final d = today.subtract(Duration(days: actualDays - 1 - i));
      dates.add(d);
      dayIds.add(DashboardRepository.todayDocId(d));
    }

    const batchSize = 7;
    final calorieVals = <int>[];
    for (var batchStart = 0; batchStart < actualDays; batchStart += batchSize) {
      final batchEnd = math.min(batchStart + batchSize, actualDays);
      final slice = dayIds.sublist(batchStart, batchEnd);
      final batchCalories = await Future.wait(
        slice.map((id) => _mealsCaloriesForDay(uid, id)),
      );
      calorieVals.addAll(batchCalories);
    }

    return List.generate(
      actualDays,
      (i) => CaloriesDayPoint(date: dates[i], calories: calorieVals[i]),
    );
  }
  Future<List<WaterDayPoint>> getWaterMlHistoryDays(int days) async {
    final uid = _uid();
    final today = _dateOnly(DateTime.now());
    final dates = <DateTime>[];
    final dayIds = <String>[];
    for (var i = 0; i < days; i++) {
      final d = today.subtract(Duration(days: days - 1 - i));
      dates.add(d);
      dayIds.add(DashboardRepository.todayDocId(d));
    }
    final futures = dayIds
        .map(
          (id) => _timedDoc(
            _db.collection('logs').doc(uid).collection('daily').doc(id),
          ),
        )
        .toList();
    final snaps = await Future.wait(futures);
    return List.generate(days, (i) {
      final snap = snaps[i];
      final g = DashboardRepository.readWaterMl(snap?.data());
      return WaterDayPoint(date: dates[i], ml: g);
    });
  }

  Future<ProgressBodyProfile> loadProgressBodyProfile() async {
    final snap = await _timedDoc(_db.collection('users').doc(_uid()));
    return _userProfileAndTargets(snap?.data() ?? {}).profile;
  }

  Future<void> saveBodyMeasurements({
    double? weightKg,
    double? chestCm,
    double? waistCm,
    double? hipsCm,
    double? neckCm,
    double? bicepsCm,
    double? calfCm,
  }) async {
    final uid = _uid();
    final patch = <String, dynamic>{};
    void putCm(String key, double? v) {
      if (v != null && v > 0 && v < 400) patch[key] = v;
    }

    putCm('chestCm', chestCm);
    putCm('waistCm', waistCm);
    putCm('hipsCm', hipsCm);
    putCm('neckCm', neckCm);
    putCm('bicepsCm', bicepsCm);
    putCm('calfCm', calfCm);

    if (weightKg != null && weightKg > 20 && weightKg < 400) {
      patch['currentWeight'] = weightKg;
      patch['weightKg'] = weightKg;
    }

    if (patch.isNotEmpty) {
      try {
        await _db.collection('users').doc(uid).update(patch);
      } catch (_) {
        await _db.collection('users').doc(uid).set(patch, SetOptions(merge: true));
      }
    }

    final recordedAt = Timestamp.fromDate(DateTime.now());
    final measurementsCol =
        _db.collection('users').doc(uid).collection('measurements');
    final cmTypes = <String, double?>{
      'chest': chestCm,
      'waist': waistCm,
      'hips': hipsCm,
      'neck': neckCm,
      'biceps': bicepsCm,
      'calf': calfCm,
    };
    for (final e in cmTypes.entries) {
      final v = e.value;
      if (v == null || v <= 0 || v >= 400) continue;
      await measurementsCol.add({
        'type': e.key,
        'value': v,
        'unit': 'см',
        'source': 'manual_measurements',
        'recordedAt': recordedAt,
      });
    }

    if (weightKg != null && weightKg > 20 && weightKg < 400) {
      await _db.collection('users').doc(uid).collection('measurements').add({
        'type': 'weight',
        'value': weightKg,
        'unit': 'kg',
        'source': 'manual_measurements',
        'recordedAt': recordedAt,
      });
      await logWeight(weightKg, DateTime.now(), source: 'manual_measurements');
    }
  }

  /// Збереження набору вимірів і ваги за конкретну календарну дату (наприклад з чату Apri).
  /// Записи в `measurements` сумісні з графіками: `type`, `value`, `recordedAt`.
  Future<void> saveBodyMeasurementsForDate({
    required DateTime date,
    double? weightKg,
    double? chestCm,
    double? waistCm,
    double? hipsCm,
    double? neckCm,
    double? bicepsCm,
    double? calfCm,
  }) async {
    final uid = _uid();
    final day = _dateOnly(date);
    final recordedAt = DateTime(day.year, day.month, day.day, 12);

    Future<void> addMeasurement(String type, double value, String unit) async {
      await _db.collection('users').doc(uid).collection('measurements').add({
        'type': type,
        'value': value,
        'unit': unit,
        'source': 'apri_chat',
        'recordedAt': Timestamp.fromDate(recordedAt),
      });
    }

    if (weightKg != null && weightKg > 20 && weightKg < 400) {
      await addMeasurement('weight', weightKg, 'кг');
      await logWeight(weightKg, day, source: 'apri_chat');
    }

    Future<void> putCm(String type, double? v) async {
      if (v != null && v > 0 && v < 400) {
        await addMeasurement(type, v, 'см');
      }
    }

    await putCm('chest', chestCm);
    await putCm('waist', waistCm);
    await putCm('hips', hipsCm);
    await putCm('neck', neckCm);
    await putCm('biceps', bicepsCm);
    await putCm('calf', calfCm);

    final today = _dateOnly(DateTime.now());
    final isToday =
        day.year == today.year && day.month == today.month && day.day == today.day;

    if (weightKg != null && weightKg > 20 && weightKg < 400 && isToday) {
      try {
        await _db.collection('users').doc(uid).update({
          'currentWeight': weightKg,
          'weightKg': weightKg,
        });
      } catch (_) {
        await _db.collection('users').doc(uid).set(
              {
                'currentWeight': weightKg,
                'weightKg': weightKg,
              },
              SetOptions(merge: true),
            );
      }
    }
  }

  Future<void> logWeight(
    double weight,
    DateTime date, {
    String source = 'weight_log',
  }) async {
    final uid = _uid();
    final d = _dateOnly(date);
    final id = DashboardRepository.todayDocId(d);
    await _db.collection('users').doc(uid).collection('weight_log').doc(id).set(
      {
        'weight': weight,
        'date': Timestamp.fromDate(d),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    try {
      await _db.collection('users').doc(uid).collection('weightLogs').add({
        'weight': weight,
        'date': Timestamp.fromDate(d),
        'recordedAt': FieldValue.serverTimestamp(),
        'source': source,
      });
    } catch (_) {}
  }

  Future<int> _mealsCaloriesForDay(String uid, String dayId) async {
    final dayRef = _db
        .collection('logs')
        .doc(uid)
        .collection('daily')
        .doc(dayId);

    QuerySnapshot<Map<String, dynamic>>? mealsSnap;
    try {
      mealsSnap = await dayRef
          .collection('meals')
          .get(_serverAndCache)
          .timeout(_fireTimeout);
    } catch (e, st) {
      developer.log(
        'meals subcollection get',
        name: 'ProgressRepository',
        error: e,
        stackTrace: st,
      );
    }

    var sum = 0;
    if (mealsSnap != null) {
      for (final doc in mealsSnap.docs) {
        final data = doc.data();
        final fromEntries = _sumEntries(data['entries']);
        if (fromEntries > 0) {
          sum += fromEntries;
        } else {
          sum += (data['calories'] as num?)?.round() ?? 0;
        }
      }
    }
    if (sum > 0) return sum;

    DocumentSnapshot<Map<String, dynamic>>? dailySnap;
    try {
      dailySnap = await dayRef.get(_serverAndCache).timeout(_fireTimeout);
    } catch (e, st) {
      developer.log(
        'daily doc get',
        name: 'ProgressRepository',
        error: e,
        stackTrace: st,
      );
    }
    return (dailySnap?.data()?['calories'] as num?)?.round() ?? 0;
  }

  int _sumEntries(dynamic raw) {
    if (raw is! List) return 0;
    var s = 0;
    for (final e in raw) {
      if (e is Map<String, dynamic>) {
        s += (e['calories'] as num?)?.round() ?? 0;
      } else if (e is Map) {
        final m = Map<String, dynamic>.from(e.cast<String, dynamic>());
        s += (m['calories'] as num?)?.round() ?? 0;
      }
    }
    return s;
  }

  /// Цільова вага з профілю користувача.
  Future<double?> getTargetWeightKg() async {
    final snap = await _timedDoc(_db.collection('users').doc(_uid()));
    return (snap?.data()?['targetWeightKg'] as num?)?.toDouble();
  }

  /// Денна норма калорій та цілі БЖВ (г/день).
  Future<({int dailyKcal, int targetProteinG, int targetFatG, int targetCarbsG})>
      getCalorieAndMacroTargets() async {
    final snap = await _timedDoc(_db.collection('users').doc(_uid()));
    final t = _userProfileAndTargets(snap?.data() ?? {});
    return (
      dailyKcal: t.dailyKcal,
      targetProteinG: t.targetProteinG,
      targetFatG: t.targetFatG,
      targetCarbsG: t.targetCarbsG,
    );
  }

  /// Середній денний БЖЗ за останні 7 днів.
  Future<MacroTotals> getAvgDailyMacrosLast7Days() async {
    final uid = _uid();
    final today = _dateOnly(DateTime.now());
    final weekEnd = today;
    final futures = List.generate(
      7,
      (i) {
        final d = weekEnd.subtract(Duration(days: 6 - i));
        return _macrosForDay(uid, DashboardRepository.todayDocId(d));
      },
    );
    final rows = await Future.wait(futures);
    var p = 0, f = 0, c = 0;
    for (final m in rows) {
      p += m.proteinsG;
      f += m.fatsG;
      c += m.carbsG;
    }
    return MacroTotals(
      proteinsG: p ~/ 7,
      fatsG: f ~/ 7,
      carbsG: c ~/ 7,
    );
  }

  Future<MacroTotals> _macrosForDay(String uid, String dayId) async {
    QuerySnapshot<Map<String, dynamic>>? meals;
    try {
      meals = await _db
          .collection('logs')
          .doc(uid)
          .collection('daily')
          .doc(dayId)
          .collection('meals')
          .get(_serverAndCache)
          .timeout(_fireTimeout);
    } catch (e, st) {
      developer.log(
        'macros meals get',
        name: 'ProgressRepository',
        error: e,
        stackTrace: st,
      );
    }

    var p = 0, fat = 0, carb = 0;
    if (meals != null) {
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
          fat += (m['fats'] as num?)?.round() ?? 0;
          carb += (m['carbs'] as num?)?.round() ?? 0;
        }
      }
    }
    return MacroTotals(proteinsG: p, fatsG: fat, carbsG: carb);
  }
}
