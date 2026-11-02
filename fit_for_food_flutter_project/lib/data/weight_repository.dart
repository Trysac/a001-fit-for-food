import 'dart:convert';

import 'package:fit_for_food_flutter_project/data/key_value_store.dart';
import 'package:fit_for_food_flutter_project/domain/weight_entry.dart';

/// Stores one [WeightEntry] per day, sorted by day.
class WeightRepository {
  WeightRepository(this._store) : _entries = _decode(_store.read(storageKey));

  static const storageKey = 'weights.v1';

  final KeyValueStore _store;
  final List<WeightEntry> _entries;

  static List<WeightEntry> _decode(String? raw) {
    if (raw == null) return [];
    try {
      final list = (jsonDecode(raw) as List)
          .map((e) => WeightEntry.fromJson(e as Map<String, Object?>))
          .toList();
      list.sort((a, b) => a.day.compareTo(b.day));
      return list;
    } on Object {
      return [];
    }
  }

  List<WeightEntry> get all => List.unmodifiable(_entries);

  WeightEntry? get latest => _entries.isEmpty ? null : _entries.last;

  /// Records [weightKg] for [day], replacing an earlier value of that day.
  Future<void> record(String day, double weightKg) {
    _entries.removeWhere((e) => e.day == day);
    _entries.add(WeightEntry(day: day, weightKg: weightKg));
    _entries.sort((a, b) => a.day.compareTo(b.day));
    return _store.write(
      storageKey,
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> clear() {
    _entries.clear();
    return _store.delete(storageKey);
  }
}
