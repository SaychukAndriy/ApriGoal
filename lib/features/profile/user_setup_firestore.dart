import '../onboarding/models/user_setup_data.dart';
import '../onboarding/utils/harris_benedict.dart';

/// Зчитування полів `users/{uid}` у [UserSetupData] для екрана «Ціль і параметри».
UserSetupData userSetupFromFirestoreMap(Map<String, dynamic> d) {
  final data = UserSetupData();

  final g = d['goal'] as String?;
  data.goal = switch (g) {
    'lose' => AppFitnessGoal.loseWeight,
    'gain' => AppFitnessGoal.gainMuscle,
    _ => AppFitnessGoal.stayFit,
  };

  if (d['genderPreferNotSay'] == true ||
      (d['gender'] as String?) == 'unspecified') {
    data.genderPreferNotSay = true;
    data.genderChosen = true;
  } else {
    final gender = d['gender'] as String?;
    data.gender = gender == 'female' ? HbGender.female : HbGender.male;
    data.genderChosen = true;
  }

  final act = d['activity'] as String?;
  data.activity = switch (act) {
    'low' => ActivityLevelFive.sedentary,
    'high' => ActivityLevelFive.high,
    'medium' => ActivityLevelFive.moderate,
    _ => ActivityLevelFive.light,
  };

  final bd = d['birthDate'];
  if (bd is String && bd.isNotEmpty) {
    try {
      data.birthDate = DateTime.parse(bd);
      if (data.birthDate != null) {
        data.birthYear = data.birthDate!.year;
      }
    } catch (_) {}
  } else {
    data.birthYear = (d['birthYear'] as num?)?.toInt() ?? 2000;
  }

  data.weightKg = (d['weightKg'] as num?)?.toDouble() ?? 70;
  data.heightCm = (d['heightCm'] as num?)?.toDouble() ?? 170;
  data.targetWeightKg = (d['targetWeightKg'] as num?)?.toDouble() ?? 68;
  return data;
}
