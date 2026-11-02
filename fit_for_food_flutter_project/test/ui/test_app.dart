import 'package:fit_for_food_flutter_project/app.dart';
import 'package:fit_for_food_flutter_project/data/food_catalog.dart';
import 'package:fit_for_food_flutter_project/data/key_value_store.dart';
import 'package:fit_for_food_flutter_project/domain/food.dart';
import 'package:fit_for_food_flutter_project/domain/user_profile.dart';
import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const testFoods = [
  Food(
    id: 'banana',
    name: 'Banana',
    category: FoodCategory.fruit,
    kcal: 89,
    protein: 1.1,
    carbs: 23,
    fat: 0.3,
    servingGrams: 118,
    servingLabel: '1 medium',
  ),
  Food(
    id: 'white_rice_cooked',
    name: 'White rice, cooked',
    category: FoodCategory.grain,
    kcal: 130,
    protein: 2.7,
    carbs: 28,
    fat: 0.3,
    servingGrams: 150,
    servingLabel: '1 cup',
  ),
];

const testProfile = UserProfile(
  name: 'Luis',
  sex: Sex.male,
  age: 30,
  heightCm: 180,
  weightKg: 80,
  goalWeightKg: 80,
  activityLevel: ActivityLevel.moderate,
);

/// Pumps the app with in-memory storage at a fixed clock (noon).
Future<TrackerController> pumpTestApp(
  WidgetTester tester, {
  UserProfile? profile,
  Size size = const Size(412, 915),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = TrackerController(
    store: InMemoryKeyValueStore(),
    catalog: FoodCatalog(testFoods),
    clock: () => DateTime(2026, 3, 10, 12),
  );
  if (profile != null) await controller.saveProfile(profile);
  await tester.pumpWidget(FitForFoodApp(controller: controller));
  await tester.pumpAndSettle();
  return controller;
}
