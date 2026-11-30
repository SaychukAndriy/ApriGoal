import 'dart:convert';

import '../utils/harris_benedict.dart';

enum AppFitnessGoal { loseWeight, stayFit, gainMuscle }

enum ActivityLevelFive {
  sedentary,
  light,
  moderate,
  high,
  veryHigh,
}

class MacroGrams {
  const MacroGrams({
    required this.proteinG,
    required this.fatG,
    required this.carbsG,
  });
  final int proteinG;
  final int fatG;
  final int carbsG;
}

/// Дані квізу онбордингу → Firestore після реєстрації.
class UserSetupData {
  UserSetupData({
    this.goal,
    this.gender = HbGender.female,
    this.activity = ActivityLevelFive.light,
    this.birthDate,
    this.birthYear = 2000,
    this.weightKg = 70,
    this.targetWeightKg = 68,
    this.skippedTarget = false,
    this.heightCm = 170,
    this.genderPreferNotSay = false,
    this.genderChosen = false,
  });

  /// null доки користувач явно не обере ціль на онбордингу.
  AppFitnessGoal? goal;
  HbGender gender;
  ActivityLevelFive activity;
  DateTime? birthDate;
  int birthYear;
  double weightKg;
  double targetWeightKg;
  bool skippedTarget;
  double heightCm;
  /// «Не хочу казати» для статі → усереднюємо BMR між чол. / жін. формулами.
  bool genderPreferNotSay;
  bool genderChosen;

  int get age {
    final dob = birthDate;
    if (dob != null) {
      final now = DateTime.now();
      var a = now.year - dob.year;
      if (now.month < dob.month ||
          (now.month == dob.month && now.day < dob.day)) {
        a--;
      }
      return a.clamp(14, 120);
    }
    final y = DateTime.now().year;
    return (y - birthYear).clamp(14, 120);
  }

  HbGoal get hbGoal {
    final g = goal;
    if (g == null) return HbGoal.maintain;
    return switch (g) {
      AppFitnessGoal.loseWeight => HbGoal.lose,
      AppFitnessGoal.stayFit => HbGoal.maintain,
      AppFitnessGoal.gainMuscle => HbGoal.gain,
    };
  }

  /// Коефіцієнт активності для TDEE (Mifflin–St Jeor pipeline).
  double get activityTdeeMultiplier => switch (activity) {
        ActivityLevelFive.sedentary => 1.2,
        ActivityLevelFive.light => 1.375,
        ActivityLevelFive.moderate => 1.55,
        ActivityLevelFive.high => 1.725,
        ActivityLevelFive.veryHigh => 1.9,
      };

  String get firestoreGoal =>
      switch (goal ?? AppFitnessGoal.stayFit) {
        AppFitnessGoal.loseWeight => 'lose',
        AppFitnessGoal.stayFit => 'maintain',
        AppFitnessGoal.gainMuscle => 'gain',
      };

  String get firestoreGender =>
      genderPreferNotSay ? 'unspecified' : (gender == HbGender.female ? 'female' : 'male');

  String get firestoreActivity => switch (activity) {
        ActivityLevelFive.sedentary => 'low',
        ActivityLevelFive.light => 'medium',
        ActivityLevelFive.moderate => 'medium',
        ActivityLevelFive.high => 'high',
        ActivityLevelFive.veryHigh => 'high',
      };

  HarrisBenedictResult computeHarris() {
    if (genderPreferNotSay) {
      final rf = computeHarrisBenedict(
        gender: HbGender.female,
        weightKg: weightKg,
        heightCm: heightCm,
        age: age,
        activityMultiplier: activityTdeeMultiplier,
        goal: hbGoal,
      );
      final rm = computeHarrisBenedict(
        gender: HbGender.male,
        weightKg: weightKg,
        heightCm: heightCm,
        age: age,
        activityMultiplier: activityTdeeMultiplier,
        goal: hbGoal,
      );
      return HarrisBenedictResult(
        bmr: (rf.bmr + rm.bmr) / 2,
        tdee: (rf.tdee + rm.tdee) / 2,
        dailyCalories: ((rf.dailyCalories + rm.dailyCalories) / 2).round(),
      );
    }
    return computeHarrisBenedict(
      gender: gender,
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
      activityMultiplier: activityTdeeMultiplier,
      goal: hbGoal,
    );
  }

  MacroGrams computeMacros() {
    final kcal = computeHarris().dailyCalories;
    return macroGramsFromCaloriesAndWeight(
      dailyCalories: kcal,
      weightKg: weightKg,
    );
  }

  (double weeklyKg, int weeks) projectedProgress() {
    final diff = targetWeightKg - weightKg;
    if (diff.abs() < 0.25) return (0, 0);
    const maxWeekly = 0.85;
    final w = (diff.abs() / maxWeekly).ceil().clamp(1, 520);
    final weekly = diff / w;
    return (weekly, w);
  }

  DateTime projectedGoalDate() {
    final (_, w) = projectedProgress();
    if (w == 0) return DateTime.now();
    return DateTime.now().add(Duration(days: w * 7));
  }

  Map<String, dynamic> toFirestore(String? email, String? displayName) {
    final hb = computeHarris();
    final m = computeMacros();
    return {
      'email': email,
      'displayName': displayName ?? email,
      'gender': firestoreGender,
      'genderPreferNotSay': genderPreferNotSay,
      'age': age,
      'birthDate':
          birthDate?.toIso8601String().split('T').first,
      'weightKg': weightKg,
      'currentWeight': weightKg,
      'heightCm': heightCm,
      'targetWeightKg': targetWeightKg,
      'goal': firestoreGoal,
      'activity': firestoreActivity,
      'dailyCalories': hb.dailyCalories,
      'bmr': hb.bmr,
      'tdee': hb.tdee,
      'targetProteinG': m.proteinG,
      'targetFatG': m.fatG,
      'targetCarbsG': m.carbsG,
      'proteinG': m.proteinG,
      'fatG': m.fatG,
      'carbsG': m.carbsG,
    };
  }

  Map<String, dynamic> toJson() => {
        'goal': goal?.index,
        'gender': gender.index,
        'activity': activity.index,
        'birthDate': birthDate?.toIso8601String(),
        'birthYear': birthYear,
        'weightKg': weightKg,
        'targetWeightKg': targetWeightKg,
        'skippedTarget': skippedTarget,
        'heightCm': heightCm,
        'genderPreferNotSay': genderPreferNotSay,
        'genderChosen': genderChosen,
      };

  factory UserSetupData.fromJson(Map<String, dynamic> j) {
    int cx(int? i, int len) =>
        len <= 0 ? 0 : (i ?? 0).clamp(0, len - 1);

    DateTime? parseDob() {
      final raw = j['birthDate'];
      if (raw is String && raw.isNotEmpty) {
        try {
          return DateTime.parse(raw);
        } catch (_) {}
      }
      return null;
    }

    final dob = parseDob();
    final birthYearStored = (j['birthYear'] as num?)?.toInt();

    AppFitnessGoal? parsedGoal() {
      if (!j.containsKey('goal')) {
        return AppFitnessGoal.stayFit;
      }
      final gv = j['goal'];
      if (gv == null) return null;
      return AppFitnessGoal.values[
          cx((gv as num).toInt(), AppFitnessGoal.values.length)];
    }

    final by = dob?.year ?? birthYearStored ?? 2000;

    return UserSetupData(
      goal: parsedGoal(),
      gender: HbGender.values[
          cx((j['gender'] as num?)?.toInt(), HbGender.values.length)],
      activity: ActivityLevelFive.values[cx(
        (j['activity'] as num?)?.toInt(),
        ActivityLevelFive.values.length,
      )],
      birthDate: dob,
      birthYear: by,
      weightKg: (j['weightKg'] as num?)?.toDouble() ?? 70,
      targetWeightKg: (j['targetWeightKg'] as num?)?.toDouble() ?? 68,
      skippedTarget: j['skippedTarget'] as bool? ?? false,
      heightCm: (j['heightCm'] as num?)?.toDouble() ?? 170,
      genderPreferNotSay: j['genderPreferNotSay'] as bool? ?? false,
      genderChosen: j['genderChosen'] as bool? ?? true,
    );
  }

  static UserSetupData? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserSetupData.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  String serialize() => jsonEncode(toJson());
}

/// Білок 1.8 г/кг (або 1.5 г/кг якщо вуглеводи <50 г), жир 1.0–1.35 г/кг, решта — вуглеводи.
MacroGrams macroGramsFromCaloriesAndWeight({
  required int dailyCalories,
  required double weightKg,
}) {
  final w = weightKg.clamp(35.0, 220.0);
  var proteinPerKg = 1.8;
  var proteinG = (proteinPerKg * w).round();
  var fatG = (1.0 * w).round();
  var kcalP = proteinG * 4;
  var kcalF = fatG * 9;
  var carbsG = ((dailyCalories - kcalP - kcalF) / 4).round();

  if (carbsG < 50) {
    proteinPerKg = 1.5;
    proteinG = (proteinPerKg * w).round();
    kcalP = proteinG * 4;
    fatG = (1.2 * w).round();
    kcalF = fatG * 9;
    carbsG = ((dailyCalories - kcalP - kcalF) / 4).round();
  }
  if (carbsG < 50) {
    fatG = (1.35 * w).round().clamp(30, 300);
    kcalF = fatG * 9;
    carbsG = ((dailyCalories - kcalP - kcalF) / 4).round();
  }

  proteinG = proteinG.clamp(40, 350);
  fatG = fatG.clamp(25, 250);
  carbsG = carbsG.clamp(50, 600);

  return MacroGrams(
    proteinG: proteinG,
    fatG: fatG,
    carbsG: carbsG,
  );
}
