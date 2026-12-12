import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart' as preferences;

import '../models/meal.dart';

class FavoritesStorage {
  static const String _storageKey = 'favorite_meals_v1';
  final preferences.SharedPreferences _prefs;
  List<Meal> _meals = [];

  FavoritesStorage._(this._prefs);

  static Future<FavoritesStorage> create() async {
    final prefs = await preferences.SharedPreferences.getInstance();
    final storage = FavoritesStorage._(prefs);
    await storage.load();
    return storage;
  }

  List<Meal> get meals => List.unmodifiable(_meals);
  bool isFavorite(String mealId) => _meals.any((m) => m.id == mealId);

  Future<void> load() async {
    final rawStrings = _prefs.getStringList(_storageKey) ?? <String>[];
    final meals = <Meal>[];
    for (final raw in rawStrings) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          meals.add(
            Meal.fromStorage(Map<String, dynamic>.from(decoded)),
          );
        }
      } catch (_) {
        // Ignore malformed entries left behind by older app versions.
      }
    }
    _meals = meals;
  }

  Future<void> toggle(Meal meal) async {
    final updated = List<Meal>.from(_meals);
    if (updated.any((m) => m.id == meal.id)) {
      updated.removeWhere((m) => m.id == meal.id);
    } else {
      updated.add(meal);
    }
    await _save(updated);
    _meals = updated;
  }

  Future<void> remove(String mealId) async {
    final updated = List<Meal>.from(_meals);
    updated.removeWhere((m) => m.id == mealId);
    await _save(updated);
    _meals = updated;
  }

  Future<void> _save(List<Meal> meals) async {
    final encoded = meals.map((m) => jsonEncode(m.toJson())).toList();
    final saved = await _prefs.setStringList(_storageKey, encoded);
    if (!saved) {
      throw Exception('Could not save favorite meals.');
    }
  }
}
