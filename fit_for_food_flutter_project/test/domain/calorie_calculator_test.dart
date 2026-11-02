import 'package:fit_for_food_flutter_project/domain/calorie_calculator.dart';
import 'package:fit_for_food_flutter_project/domain/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

UserProfile profile({
  Sex sex = Sex.male,
  int age = 30,
  double height = 180,
  double weight = 80,
  double? goal,
  ActivityLevel activity = ActivityLevel.moderate,
}) => UserProfile(
  name: 'Test',
  sex: sex,
  age: age,
  heightCm: height,
  weightKg: weight,
  goalWeightKg: goal ?? weight,
  activityLevel: activity,
);

void main() {
  group('Mifflin-St Jeor BMR', () {
    test('male: 10w + 6.25h - 5a + 5', () {
      // 800 + 1125 - 150 + 5
      expect(CalorieCalculator.bmr(profile()), closeTo(1780, 0.001));
    });

    test('female: 10w + 6.25h - 5a - 161', () {
      final p = profile(sex: Sex.female, age: 25, height: 165, weight: 60);
      // 600 + 1031.25 - 125 - 161
      expect(CalorieCalculator.bmr(p), closeTo(1345.25, 0.001));
    });
  });

  test('TDEE multiplies BMR by the activity factor', () {
    for (final level in ActivityLevel.values) {
      final p = profile(activity: level);
      expect(CalorieCalculator.tdee(p), closeTo(1780 * level.factor, 0.001));
    }
  });

  group('goal', () {
    test('maintain within 0.5 kg of the current weight', () {
      expect(
        CalorieCalculator.goalFor(profile(goal: 80.4)),
        WeightGoal.maintain,
      );
      expect(
        CalorieCalculator.goalFor(profile(goal: 79.6)),
        WeightGoal.maintain,
      );
    });

    test('lose and gain outside the tolerance', () {
      expect(CalorieCalculator.goalFor(profile(goal: 75)), WeightGoal.lose);
      expect(CalorieCalculator.goalFor(profile(goal: 85)), WeightGoal.gain);
    });
  });

  group('daily targets', () {
    test('maintenance equals TDEE rounded to 10 kcal', () {
      // 1780 * 1.55 = 2759
      final t = CalorieCalculator.targetsFor(profile());
      expect(t.kcal, 2760);
      expect(t.goal, WeightGoal.maintain);
    });

    test('losing subtracts 500 kcal', () {
      expect(CalorieCalculator.targetsFor(profile(goal: 72)).kcal, 2260);
    });

    test('gaining adds 300 kcal', () {
      expect(CalorieCalculator.targetsFor(profile(goal: 90)).kcal, 3060);
    });

    test('weight loss never goes below the safety floor', () {
      final female = profile(
        sex: Sex.female,
        age: 25,
        height: 165,
        weight: 60,
        goal: 55,
        activity: ActivityLevel.sedentary,
      );
      // 1345.25 * 1.2 - 500 = 1114.3 -> floor
      expect(CalorieCalculator.targetsFor(female).kcal, 1200);

      final male = profile(
        age: 70,
        height: 150,
        weight: 50,
        goal: 45,
        activity: ActivityLevel.sedentary,
      );
      // TDEE 1311 kcal is below the 1500 kcal floor, so the target stays at
      // maintenance instead of rising above it.
      expect(CalorieCalculator.targetsFor(male).kcal, 1310);
    });

    test('losing never targets more than maintaining', () {
      // TDEE 991.8 kcal is already below the 1200 kcal floor.
      final maintain = profile(
        sex: Sex.female,
        age: 80,
        height: 150,
        weight: 45,
        activity: ActivityLevel.sedentary,
      );
      final lose = profile(
        sex: Sex.female,
        age: 80,
        height: 150,
        weight: 45,
        goal: 44,
        activity: ActivityLevel.sedentary,
      );

      expect(CalorieCalculator.targetsFor(maintain).kcal, 990);
      expect(CalorieCalculator.targetsFor(lose).kcal, 990);
    });

    test('macros split energy 25% protein, 50% carbs, 25% fat', () {
      final t = CalorieCalculator.targetsFor(profile());
      expect(t.proteinGrams, (2760 * 0.25 / 4).round());
      expect(t.carbsGrams, (2760 * 0.5 / 4).round());
      expect(t.fatGrams, (2760 * 0.25 / 9).round());
    });
  });
}
