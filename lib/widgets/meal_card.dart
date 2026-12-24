import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../screens/meal_details.dart';
import '../services/favorites_service.dart';

class MealCard extends StatelessWidget {
  final Meal meal;

  const MealCard({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Stack(
        children: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MealDetailScreen(mealId: meal.id),
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Image.network(
                    meal.thumbnail,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                      color: Color(0xFFE8D8CC),
                      child: Icon(Icons.restaurant, size: 48),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                  child: Text(
                    meal.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: Material(
              color: Colors.white.withValues(alpha: 0.92),
              shape: const CircleBorder(),
              child: AnimatedBuilder(
                animation: FavoritesService.instance,
                builder: (context, child) {
                  final favorite = FavoritesService.instance.isFavorite(meal);
                  return IconButton(
                    tooltip: favorite ? 'Отстрани од омилени' : 'Додај во омилени',
                    visualDensity: VisualDensity.compact,
                    onPressed: () async {
                      await FavoritesService.instance.toggleFavorite(meal);
                    },
                    icon: Icon(
                      favorite ? Icons.favorite : Icons.favorite_border,
                      color: favorite ? Colors.red : Colors.black87,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
