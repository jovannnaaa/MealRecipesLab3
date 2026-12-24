import 'package:flutter/material.dart';

import '../services/favorites_service.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/meal_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Омилени рецепти'),
      body: AnimatedBuilder(
        animation: FavoritesService.instance,
        builder: (context, child) {
          final favorites = FavoritesService.instance.favorites;
          if (favorites.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                    SizedBox(height: 12),
                    Text('Сè уште немате омилени рецепти.',
                        textAlign: TextAlign.center),
                    SizedBox(height: 6),
                    Text('Притиснете го срцето на некој рецепт.',
                        textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.82,
            ),
            itemCount: favorites.length,
            itemBuilder: (context, index) => MealCard(meal: favorites[index]),
          );
        },
      ),
    );
  }
}
