import 'dart:convert';

import 'package:fit_for_food_flutter_project/domain/food.dart';
import 'package:flutter/services.dart';

/// Read-only catalog of foods bundled with the app in
/// `assets/data/foods.json`.
class FoodCatalog {
  FoodCatalog(List<Food> foods)
    : foods = List.unmodifiable(
        [...foods]..sort((a, b) => a.name.compareTo(b.name)),
      ),
      _byId = {for (final f in foods) f.id: f};

  static const assetPath = 'assets/data/foods.json';

  final List<Food> foods;
  final Map<String, Food> _byId;

  static Future<FoodCatalog> load([AssetBundle? bundle]) async {
    final raw = await (bundle ?? rootBundle).loadString(assetPath);
    return FoodCatalog.fromJsonString(raw);
  }

  factory FoodCatalog.fromJsonString(String raw) {
    final json = jsonDecode(raw) as Map<String, Object?>;
    final foods = (json['foods'] as List)
        .map((e) => Food.fromJson(e as Map<String, Object?>))
        .toList();
    return FoodCatalog(foods);
  }

  Food? byId(String id) => _byId[id];

  /// Foods whose name contains every word of [query] (case-insensitive),
  /// optionally limited to [category]. Names starting with the query rank
  /// first.
  List<Food> search(String query, {FoodCategory? category}) {
    final words = query.toLowerCase().split(RegExp(r'\s+'))
      ..removeWhere((w) => w.isEmpty);
    final matches = foods.where((f) {
      if (category != null && f.category != category) return false;
      final name = f.name.toLowerCase();
      return words.every(name.contains);
    }).toList();
    if (words.isNotEmpty) {
      final first = words.first;
      matches.sort((a, b) {
        final aStarts = a.name.toLowerCase().startsWith(first) ? 0 : 1;
        final bStarts = b.name.toLowerCase().startsWith(first) ? 0 : 1;
        if (aStarts != bStarts) return aStarts - bStarts;
        return a.name.compareTo(b.name);
      });
    }
    return matches;
  }
}
