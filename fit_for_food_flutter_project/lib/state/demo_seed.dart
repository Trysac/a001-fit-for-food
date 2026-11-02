import 'package:fit_for_food_flutter_project/domain/date_key.dart';
import 'package:fit_for_food_flutter_project/domain/meal_type.dart';
import 'package:fit_for_food_flutter_project/domain/user_profile.dart';
import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';

/// Fills an empty app with a sample profile and two weeks of entries.
///
/// Only used by builds made with `--dart-define=DEMO=true` (screenshots and
/// quick previews); normal builds never call it.
Future<void> seedDemoData(TrackerController controller) async {
  if (controller.hasProfile) return;
  final catalog = controller.catalog;
  final today = startOfDay(controller.now);

  // Day plans: (meal, food id, grams). Rotated over the past days.
  const plans = [
    [
      (MealType.breakfast, 'rolled_oats_dry', 50.0),
      (MealType.breakfast, 'banana', 118.0),
      (MealType.breakfast, 'black_coffee', 240.0),
      (MealType.lunch, 'lomo_saltado', 350.0),
      (MealType.snack, 'greek_yogurt_plain_nonfat', 170.0),
      (MealType.dinner, 'quinoa_cooked', 150.0),
      (MealType.dinner, 'chicken_breast_grilled', 150.0),
    ],
    [
      (MealType.breakfast, 'whole_wheat_bread', 64.0),
      (MealType.breakfast, 'egg_boiled', 100.0),
      (MealType.breakfast, 'orange_juice', 248.0),
      (MealType.lunch, 'arroz_con_pollo', 350.0),
      (MealType.snack, 'apple', 182.0),
      (MealType.dinner, 'salmon_baked', 140.0),
      (MealType.dinner, 'broccoli_boiled', 150.0),
      (MealType.dinner, 'sweet_potato_baked', 130.0),
    ],
    [
      (MealType.breakfast, 'greek_yogurt_plain_nonfat', 170.0),
      (MealType.breakfast, 'granola', 50.0),
      (MealType.lunch, 'ceviche', 250.0),
      (MealType.lunch, 'sweet_potato_baked', 130.0),
      (MealType.snack, 'almonds', 28.0),
      (MealType.dinner, 'cheese_pizza', 214.0),
      (MealType.dinner, 'cola', 330.0),
    ],
  ];

  final weights = [
    82.4,
    82.1,
    82.3,
    81.9,
    81.6,
    81.7,
    81.4,
    81.2,
    81.3,
    80.9,
    80.8,
    80.6,
    80.7,
    80.4,
  ];

  await controller.saveProfile(
    const UserProfile(
      name: 'Alex',
      sex: Sex.male,
      age: 29,
      heightCm: 176,
      weightKg: 82.4,
      goalWeightKg: 76,
      activityLevel: ActivityLevel.moderate,
    ),
  );

  // Scale each day's plan to land around the target (some days above it).
  const dayFactors = [0.97, 1.04, 0.92, 1.12, 1.0, 0.95, 1.07];
  final target = controller.targets!.kcal;

  for (var i = 13; i >= 0; i--) {
    final day = dateKey(DateTime(today.year, today.month, today.day - i));
    await controller.logWeight(weights[13 - i], day: day);
    final plan = plans[i % plans.length];
    // Today only has breakfast and lunch so far.
    final items = i == 0
        ? plan.where(
            (p) => p.$1 == MealType.breakfast || p.$1 == MealType.lunch,
          )
        : plan;
    final planKcal = plan.fold<double>(
      0,
      (sum, p) => sum + (catalog.byId(p.$2)?.kcalFor(p.$3) ?? 0),
    );
    final scale = target * dayFactors[i % dayFactors.length] / planKcal;
    for (final (meal, id, grams) in items) {
      final food = catalog.byId(id);
      if (food != null) {
        // Round portions to 5 g/ml like a person would.
        final amount = ((grams * scale) / 5).round() * 5.0;
        await controller.addFood(food, amount, meal, day: day);
      }
    }
  }
}
