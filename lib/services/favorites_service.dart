import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class FavoritesService extends ChangeNotifier {
  FavoritesService._();
  static final FavoritesService instance = FavoritesService._();

  static const String _storageKey = 'favorite_meals';
  final List<Meal> _favorites = [];
  bool _loaded = false;

  List<Meal> get favorites => List.unmodifiable(_favorites);

  Future<void> loadFavorites() async {
    if (_loaded) return;
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getStringList(_storageKey) ?? [];
    _favorites
      ..clear()
      ..addAll(saved.map((item) {
        final data = jsonDecode(item) as Map<String, dynamic>;
        return Meal.fromJson(data);
      }));
    _loaded = true;
    notifyListeners();
  }

  bool isFavorite(Meal meal) =>
      _favorites.any((favorite) => favorite.id == meal.id);

  Future<void> toggleFavorite(Meal meal) async {
    if (isFavorite(meal)) {
      _favorites.removeWhere((favorite) => favorite.id == meal.id);
    } else {
      _favorites.add(meal);
    }
    notifyListeners();

    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      _storageKey,
      _favorites.map((meal) => jsonEncode({
        'idMeal': meal.id,
        'strMeal': meal.name,
        'strMealThumb': meal.thumbnail,
      })).toList(),
    );
  }
}
