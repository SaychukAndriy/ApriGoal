/// Енерговитрати та добова калорійність (Mifflin–St Jeor + TDEE + макроси за вагою).

enum HbGender { male, female }

enum HbGoal { lose, gain, maintain }

class HarrisBenedictResult {
  const HarrisBenedictResult({
    required this.bmr,
    required this.tdee,
    required this.dailyCalories,
  });

  final double bmr;
  final double tdee;
  final int dailyCalories;
}

/// BMR за Mifflin–St Jeor (ккал/день).
double computeMifflinStJeorBmr({
  required HbGender gender,
  required double weightKg,
  required double heightCm,
  required int age,
}) {
  final base = 10 * weightKg + 6.25 * heightCm - 5 * age;
  return gender == HbGender.female ? base - 161 : base + 5;
}

/// TDEE × множник активності; коригування за ціллю.
HarrisBenedictResult computeHarrisBenedict({
  required HbGender gender,
  required double weightKg,
  required double heightCm,
  required int age,
  required double activityMultiplier,
  required HbGoal goal,
}) {
  final bmr = computeMifflinStJeorBmr(
    gender: gender,
    weightKg: weightKg,
    heightCm: heightCm,
    age: age,
  );

  final tdee = bmr * activityMultiplier;

  var target = tdee;
  switch (goal) {
    case HbGoal.lose:
      target = tdee - 400;
      break;
    case HbGoal.gain:
      target = tdee + 300;
      break;
    case HbGoal.maintain:
      break;
  }

  var kcal = target.round();
  final minKcal = gender == HbGender.female ? 1200 : 1500;
  if (kcal < minKcal) kcal = minKcal;

  return HarrisBenedictResult(bmr: bmr, tdee: tdee, dailyCalories: kcal);
}
