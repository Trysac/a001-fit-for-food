import 'dart:convert';

import 'package:fit_for_food_flutter_project/data/key_value_store.dart';
import 'package:fit_for_food_flutter_project/domain/date_key.dart';
import 'package:fit_for_food_flutter_project/domain/weight_entry.dart';

/// Stores one [WeightEntry] per day, sorted by day.
class WeightRepository {
  WeightRepository(this._store) : _entries = _decode(_store.read(storageKey));

  static const storageKey = 'weights.v1';

  final KeyValueStore _store;
  final List<WeightEntry> _entries;

  /// Decodes each entry on its own and skips unreadable ones (including a
  /// day that is not a valid date key), keeping the rest.
  static List<WeightEntry> _decode(String? raw) {
    if (raw == null) return [];
    final Object? list;
    try {
      list = jsonDecode(raw);
    } on Object {
      return [];
    }
    if (list is! List) return [];
    final entries = <WeightEntry>[];
    for (final item in list) {
      try {
        final entry = WeightEntry.fromJson(item as Map<String, Object?>);
        parseDateKey(entry.day);
        entries.add(entry);
      } on Object {
        // Skip the unreadable entry.
      }
    }
    entries.sort((a, b) => a.day.compareTo(b.day));
    return entries;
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
