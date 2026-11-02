import 'package:fit_for_food_flutter_project/data/food_catalog.dart';
import 'package:fit_for_food_flutter_project/data/key_value_store.dart';
import 'package:fit_for_food_flutter_project/domain/food.dart';
import 'package:fit_for_food_flutter_project/domain/meal_type.dart';
import 'package:fit_for_food_flutter_project/domain/user_profile.dart';
import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';
import 'package:flutter_test/flutter_test.dart';

const banana = Food(
  id: 'banana',
  name: 'Banana',
  category: FoodCategory.fruit,
  kcal: 89,
  protein: 1.1,
  carbs: 23,
  fat: 0.3,
  servingGrams: 118,
  servingLabel: '1 medium',
);

const profile = UserProfile(
  name: 'Luis',
  sex: Sex.male,
  age: 30,
  heightCm: 180,
  weightKg: 80,
  goalWeightKg: 80,
  activityLevel: ActivityLevel.moderate,
);

void main() {
  late InMemoryKeyValueStore store;
  late DateTime now;
  late TrackerController controller;

  TrackerController build() => TrackerController(
        store: store,
        catalog: FoodCatalog([banana]),
        clock: () => now,
      );

  setUp(() {
    store = InMemoryKeyValueStore();
    now = DateTime(2026, 3, 10, 12);
    controller = build();
  });

  test('starts without a profile or targets', () {
    expect(controller.hasProfile, isFalse);
    expect(controller.targets, isNull);
  });

  test('saving a profile computes targets, logs weight and persists',
      () async {
    await controller.saveProfile(profile);

    expect(controller.targets!.kcal, 2760);
    expect(controller.weights.single.day, '2026-03-10');
    expect(build().profile!.name, 'Luis');
  });

  test('adding food updates today totals and notifies listeners', () async {
    var notified = 0;
    controller.addListener(() => notified++);

    await controller.addFood(banana, 200, MealType.breakfast);

    expect(controller.todayTotals.kcal, closeTo(178, 0.001));
    expect(controller.todayEntries.single.meal, MealType.breakfast);
    expect(notified, 1);
    expect(build().todayTotals.kcal, closeTo(178, 0.001));
  });

  test('entries belong to the day they were logged', () async {
    await controller.addFood(banana, 100, MealType.snack);
    now = DateTime(2026, 3, 11, 9);

    expect(controller.todayEntries, isEmpty);
    expect(controller.totalsFor('2026-03-10').kcal, closeTo(89, 0.001));
  });

  test('kcal history lists the last N days oldest first', () async {
    await controller.addFood(banana, 100, MealType.snack, day: '2026-03-08');
    await controller.addFood(banana, 100, MealType.snack);

    final history = controller.kcalHistory(3);
    expect(history.map((e) => e.key.day), [8, 9, 10]);
    expect(history.map((e) => e.value.round()), [89, 0, 89]);
  });

  test('removing an entry updates totals', () async {
    final entry = await controller.addFood(banana, 100, MealType.lunch);
    await controller.removeEntry(entry.id);
    expect(controller.todayEntries, isEmpty);
  });

  test('logging weight updates the current weight and the target', () async {
    await controller.saveProfile(profile.copyWith(goalWeightKg: 75));
    final before = controller.targets!.kcal;

    await controller.logWeight(78);

    expect(controller.profile!.weightKg, 78);
    expect(controller.weights.single.weightKg, 78);
    expect(controller.targets!.kcal, lessThan(before));
  });

  test('reset removes the profile and every entry', () async {
    await controller.saveProfile(profile);
    await controller.addFood(banana, 100, MealType.lunch);

    await controller.resetAll();

    expect(controller.hasProfile, isFalse);
    expect(controller.todayEntries, isEmpty);
    expect(controller.weights, isEmpty);
    expect(store.values, isEmpty);
  });
}
