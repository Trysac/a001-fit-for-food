import 'package:fit_for_food_flutter_project/data/diary_repository.dart';
import 'package:fit_for_food_flutter_project/data/food_catalog.dart';
import 'package:fit_for_food_flutter_project/data/key_value_store.dart';
import 'package:fit_for_food_flutter_project/data/profile_repository.dart';
import 'package:fit_for_food_flutter_project/data/weight_repository.dart';
import 'package:fit_for_food_flutter_project/domain/calorie_calculator.dart';
import 'package:fit_for_food_flutter_project/domain/date_key.dart';
import 'package:fit_for_food_flutter_project/domain/food.dart';
import 'package:fit_for_food_flutter_project/domain/food_entry.dart';
import 'package:fit_for_food_flutter_project/domain/meal_type.dart';
import 'package:fit_for_food_flutter_project/domain/nutrition.dart';
import 'package:fit_for_food_flutter_project/domain/user_profile.dart';
import 'package:fit_for_food_flutter_project/domain/weight_entry.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/foundation.dart';

/// App-wide state: the local profile, the food diary and the weight log.
class TrackerController extends ChangeNotifier {
  TrackerController({
    required KeyValueStore store,
    required this.catalog,
    DateTime Function()? clock,
  }) : _store = store,
       _profiles = ProfileRepository(store),
       _diary = DiaryRepository(store),
       _weights = WeightRepository(store),
       _clock = clock ?? DateTime.now {
    _profile = _profiles.load();
    _themeMode =
        ThemeMode.values.asNameMap()[store.read(themeModeKey)] ??
        ThemeMode.system;
  }

  static const themeModeKey = 'settings.themeMode';

  final FoodCatalog catalog;
  final KeyValueStore _store;
  final ProfileRepository _profiles;
  final DiaryRepository _diary;
  final WeightRepository _weights;
  final DateTime Function() _clock;
  UserProfile? _profile;
  int _idCounter = 0;
  late ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _store.write(themeModeKey, mode.name);
  }

  UserProfile? get profile => _profile;
  bool get hasProfile => _profile != null;

  DateTime get now => _clock();
  String get todayKey => dateKey(now);

  DailyTargets? get targets {
    final p = _profile;
    return p == null ? null : CalorieCalculator.targetsFor(p);
  }

  List<FoodEntry> entriesFor(String day) => _diary.entriesFor(day);
  List<FoodEntry> get todayEntries => _diary.entriesFor(todayKey);
  Nutrition totalsFor(String day) => _diary.totalsFor(day);
  Nutrition get todayTotals => _diary.totalsFor(todayKey);

  /// Total kcal for each of the last [days] days, oldest first (0 if empty).
  List<MapEntry<DateTime, double>> kcalHistory(int days) {
    final byDay = _diary.kcalByDay();
    final today = startOfDay(now);
    return [
      for (var i = days - 1; i >= 0; i--)
        () {
          final day = DateTime(today.year, today.month, today.day - i);
          return MapEntry(day, byDay[dateKey(day)] ?? 0.0);
        }(),
    ];
  }

  List<WeightEntry> get weights => _weights.all;

  /// Creates or updates the profile. A new current weight is also logged
  /// in the weight history for today.
  Future<void> saveProfile(UserProfile profile) async {
    final previous = _profile;
    _profile = profile;
    await _profiles.save(profile);
    if (previous == null || previous.weightKg != profile.weightKg) {
      await _weights.record(todayKey, profile.weightKg);
    }
    notifyListeners();
  }

  Future<FoodEntry> addFood(
    Food food,
    double amount,
    MealType meal, {
    String? day,
  }) async {
    final entry = FoodEntry.fromFood(
      id: '${now.microsecondsSinceEpoch}-${_idCounter++}',
      food: food,
      day: day ?? todayKey,
      meal: meal,
      amount: amount,
    );
    await _diary.add(entry);
    notifyListeners();
    return entry;
  }

  Future<void> removeEntry(String id) async {
    await _diary.remove(id);
    notifyListeners();
  }

  /// Logs today's weight and makes it the profile's current weight.
  Future<void> logWeight(double weightKg, {String? day}) async {
    await _weights.record(day ?? todayKey, weightKg);
    final p = _profile;
    if (p != null && (day == null || day == todayKey)) {
      _profile = p.copyWith(weightKg: weightKg);
      await _profiles.save(_profile!);
    }
    notifyListeners();
  }

  /// Deletes the profile and every logged entry.
  Future<void> resetAll() async {
    await _diary.clear();
    await _weights.clear();
    await _profiles.clear();
    _profile = null;
    notifyListeners();
  }
}
