import 'dart:convert';

import 'package:fit_for_food_flutter_project/data/key_value_store.dart';
import 'package:fit_for_food_flutter_project/domain/food_entry.dart';
import 'package:fit_for_food_flutter_project/domain/nutrition.dart';

/// Stores logged [FoodEntry] items, in insertion order.
class DiaryRepository {
  DiaryRepository(this._store) : _entries = _decode(_store.read(storageKey));

  static const storageKey = 'diary.v1';

  final KeyValueStore _store;
  final List<FoodEntry> _entries;

  /// Decodes each entry on its own, so one corrupted record is skipped
  /// instead of discarding (and later overwriting) the whole diary.
  static List<FoodEntry> _decode(String? raw) {
    if (raw == null) return [];
    final Object? list;
    try {
      list = jsonDecode(raw);
    } on Object {
      return [];
    }
    if (list is! List) return [];
    final entries = <FoodEntry>[];
    for (final item in list) {
      try {
        entries.add(FoodEntry.fromJson(item as Map<String, Object?>));
      } on Object {
        // Skip the unreadable entry.
      }
    }
    return entries;
  }

  Future<void> _persist() => _store.write(
    storageKey,
    jsonEncode(_entries.map((e) => e.toJson()).toList()),
  );

  List<FoodEntry> get all => List.unmodifiable(_entries);

  List<FoodEntry> entriesFor(String day) =>
      _entries.where((e) => e.day == day).toList();

  Nutrition totalsFor(String day) =>
      Nutrition.sum(entriesFor(day).map((e) => e.nutrition));

  /// Total kcal per day key, for every day that has entries.
  Map<String, double> kcalByDay() {
    final result = <String, double>{};
    for (final e in _entries) {
      result[e.day] = (result[e.day] ?? 0) + e.nutrition.kcal;
    }
    return result;
  }

  Future<void> add(FoodEntry entry) {
    _entries.add(entry);
    return _persist();
  }

  Future<void> remove(String id) {
    _entries.removeWhere((e) => e.id == id);
    return _persist();
  }

  Future<void> clear() {
    _entries.clear();
    return _store.delete(storageKey);
  }
}
