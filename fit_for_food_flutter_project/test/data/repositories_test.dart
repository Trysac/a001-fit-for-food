import 'package:fit_for_food_flutter_project/data/diary_repository.dart';
import 'package:fit_for_food_flutter_project/data/key_value_store.dart';
import 'package:fit_for_food_flutter_project/data/profile_repository.dart';
import 'package:fit_for_food_flutter_project/data/weight_repository.dart';
import 'package:fit_for_food_flutter_project/domain/food.dart';
import 'package:fit_for_food_flutter_project/domain/food_entry.dart';
import 'package:fit_for_food_flutter_project/domain/meal_type.dart';
import 'package:fit_for_food_flutter_project/domain/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

const apple = Food(
  id: 'apple',
  name: 'Apple',
  category: FoodCategory.fruit,
  kcal: 52,
  protein: 0.3,
  carbs: 14,
  fat: 0.2,
  servingGrams: 182,
  servingLabel: '1 medium',
);

const profile = UserProfile(
  name: 'Ana',
  sex: Sex.female,
  age: 28,
  heightCm: 165,
  weightKg: 64,
  goalWeightKg: 60,
  activityLevel: ActivityLevel.light,
);

FoodEntry entry(String id, String day, double grams) => FoodEntry.fromFood(
  id: id,
  food: apple,
  day: day,
  meal: MealType.lunch,
  amount: grams,
);

void main() {
  group('ProfileRepository', () {
    test('returns null when nothing is stored', () {
      expect(ProfileRepository(InMemoryKeyValueStore()).load(), isNull);
    });

    test('saves and loads every field', () async {
      final store = InMemoryKeyValueStore();
      await ProfileRepository(store).save(profile);

      final loaded = ProfileRepository(store).load()!;
      expect(loaded.toJson(), profile.toJson());
    });

    test('ignores corrupted data and can be cleared', () async {
      final store = InMemoryKeyValueStore({
        ProfileRepository.storageKey: '{oops',
      });
      final repo = ProfileRepository(store);
      expect(repo.load(), isNull);

      await repo.save(profile);
      await repo.clear();
      expect(repo.load(), isNull);
      expect(store.values, isEmpty);
    });
  });

  group('DiaryRepository', () {
    test('scales nutrition by portion size', () {
      final e = entry('1', '2026-01-01', 200);
      expect(e.nutrition.kcal, closeTo(104, 0.001));
      expect(e.nutrition.carbs, closeTo(28, 0.001));
    });

    test('persists entries and sums them per day', () async {
      final store = InMemoryKeyValueStore();
      final repo = DiaryRepository(store);
      await repo.add(entry('1', '2026-01-01', 100));
      await repo.add(entry('2', '2026-01-01', 200));
      await repo.add(entry('3', '2026-01-02', 100));

      final reloaded = DiaryRepository(store);
      expect(reloaded.entriesFor('2026-01-01').map((e) => e.id), ['1', '2']);
      expect(reloaded.totalsFor('2026-01-01').kcal, closeTo(156, 0.001));
      expect(reloaded.kcalByDay(), {
        '2026-01-01': closeTo(156, 0.001),
        '2026-01-02': closeTo(52, 0.001),
      });
    });

    test('skips a corrupted entry without losing the valid ones', () async {
      final store = InMemoryKeyValueStore();
      await DiaryRepository(store).add(entry('1', '2026-01-01', 100));
      final stored = store.read(DiaryRepository.storageKey)!;
      store.write(
        DiaryRepository.storageKey,
        stored.replaceFirst(']', ',{"id":"bad","kcal":null}]'),
      );

      final repo = DiaryRepository(store);
      expect(repo.all.map((e) => e.id), ['1']);
      await repo.add(entry('2', '2026-01-01', 100));
      expect(DiaryRepository(store).all.map((e) => e.id), ['1', '2']);
    });

    test('removes a single entry and clears everything', () async {
      final store = InMemoryKeyValueStore();
      final repo = DiaryRepository(store);
      await repo.add(entry('1', '2026-01-01', 100));
      await repo.add(entry('2', '2026-01-01', 100));

      await repo.remove('1');
      expect(DiaryRepository(store).all.map((e) => e.id), ['2']);

      await repo.clear();
      expect(DiaryRepository(store).all, isEmpty);
    });
  });

  group('WeightRepository', () {
    test('keeps one value per day, sorted by day', () async {
      final store = InMemoryKeyValueStore();
      final repo = WeightRepository(store);
      await repo.record('2026-01-03', 70);
      await repo.record('2026-01-01', 72);
      await repo.record('2026-01-03', 69.5);

      final reloaded = WeightRepository(store);
      expect(reloaded.all.map((e) => e.day), ['2026-01-01', '2026-01-03']);
      expect(reloaded.latest!.weightKg, 69.5);
    });

    test('skips entries with a corrupted day or weight', () async {
      final store = InMemoryKeyValueStore({
        WeightRepository.storageKey:
            '[{"day":"2026-01-01","weightKg":70},{"day":"not a day","weightKg":71},{"day":"2026-01-02","weightKg":null}]',
      });

      expect(WeightRepository(store).all.map((e) => e.day), ['2026-01-01']);
    });
  });
}
