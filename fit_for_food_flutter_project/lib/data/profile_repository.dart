import 'dart:convert';

import 'package:fit_for_food_flutter_project/data/key_value_store.dart';
import 'package:fit_for_food_flutter_project/domain/user_profile.dart';

/// Stores the single local [UserProfile].
class ProfileRepository {
  ProfileRepository(this._store);

  static const storageKey = 'profile.v1';

  final KeyValueStore _store;

  UserProfile? load() {
    final raw = _store.read(storageKey);
    if (raw == null) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object {
      // Corrupted or incompatible data: behave as if no profile exists.
      return null;
    }
  }

  Future<void> save(UserProfile profile) =>
      _store.write(storageKey, jsonEncode(profile.toJson()));

  Future<void> clear() => _store.delete(storageKey);
}
