import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/meal_card.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({super.key, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final ApiService _api = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<Meal> _categoryMeals = [];
  List<Meal> _visibleMeals = [];
  bool _loading = true;
  String? _error;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadCategoryMeals();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCategoryMeals() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final meals = await _api.getMealsByCategory(widget.category);
      if (!mounted) return;
      setState(() {
        _categoryMeals = meals;
        _visibleMeals = meals;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  void _searchMeals(String query) {
    _debounce?.cancel();

    if (query.trim().isEmpty) {
      setState(() => _visibleMeals = _categoryMeals);
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        final results = await _api.searchMeals(query.trim());
        if (!mounted) return;

        // search.php searches all meals, so keep only this category's meals.
        final categoryIds = _categoryMeals.map((meal) => meal.id).toSet();
        final filtered = results
            .where((meal) => categoryIds.contains(meal.id))
            .toList();

        setState(() => _visibleMeals = filtered);
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Грешка при пребарување: $error')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: widget.category),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _searchMeals,
              decoration: InputDecoration(
                hintText: 'Пребарај јадења...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _visibleMeals = _categoryMeals);
                        },
                        icon: const Icon(Icons.close),
                      ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadCategoryMeals, child: const Text('Обиди се повторно')),
          ],
        ),
      );
    }
    if (_visibleMeals.isEmpty) {
      return const Center(child: Text('Нема пронајдени јадења.'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemCount: _visibleMeals.length,
      itemBuilder: (context, index) => MealCard(meal: _visibleMeals[index]),
    );
  }
}
