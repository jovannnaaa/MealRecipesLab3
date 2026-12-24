import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_details.dart';

const String apiBase = 'https://www.themealdb.com/api/json/v1/1';

class ApiService {
  Future<dynamic> _get(String endpoint) async {
    final response = await http.get(Uri.parse('$apiBase/$endpoint'));

    if (response.statusCode != 200) {
      throw Exception('Грешка при поврзување со серверот (${response.statusCode}).');
    }

    return json.decode(response.body);
  }

  Future<List<Category>> loadCategories() async {
    final data = await _get('categories.php');
    final categories = data['categories'] as List? ?? [];
    return categories.map((item) => Category.fromJson(item)).toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final endpoint = Uri.encodeQueryComponent(category);
    final data = await _get('filter.php?c=$endpoint');
    final meals = data['meals'] as List? ?? [];
    return meals.map((item) => Meal.fromJson(item)).toList();
  }

  // TheMealDB search endpoint searches by meal name.
  Future<List<Meal>> searchMeals(String query) async {
    final endpoint = Uri.encodeQueryComponent(query);
    final data = await _get('search.php?s=$endpoint');
    final meals = data['meals'] as List? ?? [];
    return meals.map((item) => Meal.fromJson(item)).toList();
  }

  Future<MealDetails> getMealDetail(String id) async {
    final endpoint = Uri.encodeQueryComponent(id);
    final data = await _get('lookup.php?i=$endpoint');
    final meals = data['meals'] as List? ?? [];

    if (meals.isEmpty) {
      throw Exception('Рецептот не е пронајден.');
    }
    return MealDetails.fromJson(meals.first);
  }

  Future<MealDetails> getRandomMeal() async {
    final data = await _get('random.php');
    final meals = data['meals'] as List? ?? [];

    if (meals.isEmpty) {
      throw Exception('Не може да се преземе случаен рецепт.');
    }
    return MealDetails.fromJson(meals.first);
  }
}
