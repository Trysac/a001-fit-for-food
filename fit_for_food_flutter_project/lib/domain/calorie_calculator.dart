import 'dart:math';

import 'package:fit_for_food_flutter_project/domain/user_profile.dart';

enum WeightGoal {
  lose('Lose weight'),
  maintain('Maintain weight'),
  gain('Gain weight');

  const WeightGoal(this.label);

  final String label;
}

/// Daily energy and macronutrient targets.
class DailyTargets {
  const DailyTargets({
    required this.kcal,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.goal,
  });

  final int kcal;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final WeightGoal goal;
}

/// Daily calorie target based on the Mifflin-St Jeor equation.
///
/// BMR = 10 x weight(kg) + 6.25 x height(cm) - 5 x age + s, where s is +5
/// for men and -161 for women. The BMR is multiplied by the activity factor
/// (TDEE) and adjusted by the goal: -500 kcal to lose about 0.5 kg a week,
/// +300 kcal for a lean gain. Weight-loss targets never go below a safety
/// floor (1200 kcal for women, 1500 kcal for men).
class CalorieCalculator {
  const CalorieCalculator._();

  /// Goal weights within this distance of the current weight mean "maintain".
  static const double maintainToleranceKg = 0.5;
  static const int loseAdjustment = -500;
  static const int gainAdjustment = 300;
  static const int femaleFloor = 1200;
  static const int maleFloor = 1500;

  /// Share of energy for protein, carbohydrates and fat.
  static const double proteinShare = 0.25;
  static const double carbsShare = 0.50;
  static const double fatShare = 0.25;

  static double bmr(UserProfile p) {
    final base = 10 * p.weightKg + 6.25 * p.heightCm - 5 * p.age;
    return p.sex == Sex.male ? base + 5 : base - 161;
  }

  static double tdee(UserProfile p) => bmr(p) * p.activityLevel.factor;

  static WeightGoal goalFor(UserProfile p) {
    final diff = p.goalWeightKg - p.weightKg;
    if (diff < -maintainToleranceKg) return WeightGoal.lose;
    if (diff > maintainToleranceKg) return WeightGoal.gain;
    return WeightGoal.maintain;
  }

  static DailyTargets targetsFor(UserProfile p) {
    final goal = goalFor(p);
    var kcal = tdee(p);
    switch (goal) {
      case WeightGoal.lose:
        // The safety floor limits the deficit; it never raises the target
        // above maintenance for people whose TDEE is already below it.
        final floor = p.sex == Sex.male ? maleFloor : femaleFloor;
        kcal = (kcal + loseAdjustment).clamp(min(floor.toDouble(), kcal), kcal);
      case WeightGoal.gain:
        kcal += gainAdjustment;
      case WeightGoal.maintain:
        break;
    }
    final rounded = (kcal / 10).round() * 10;
    return DailyTargets(
      kcal: rounded,
      proteinGrams: (rounded * proteinShare / 4).round(),
      carbsGrams: (rounded * carbsShare / 4).round(),
      fatGrams: (rounded * fatShare / 9).round(),
      goal: goal,
    );
  }
}
