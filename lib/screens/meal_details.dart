import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal_details.dart';
import '../services/api_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  final MealDetails? initialMeal;

  const MealDetailScreen({
    super.key,
    required this.mealId,
    this.initialMeal,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final ApiService _api = ApiService();
  MealDetails? _meal;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _meal = widget.initialMeal;
    if (_meal != null) {
      _loading = false;
    } else {
      _loadMeal();
    }
  }

  Future<void> _loadMeal() async {
    try {
      final result = await _api.getMealDetail(widget.mealId);
      if (!mounted) return;
      setState(() {
        _meal = result;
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

  Future<void> _openYoutube(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !await canLaunchUrl(uri)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('YouTube линкот не може да се отвори.')),
      );
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null || _meal == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Детали за рецепт')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error ?? 'Рецептот не е пронајден.', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton(onPressed: _loadMeal, child: const Text('Обиди се повторно')),
              ],
            ),
          ),
        ),
      );
    }

    final meal = _meal!;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                meal.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    meal.thumbnail,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                      color: Color(0xFFE8D8CC),
                      child: Icon(Icons.restaurant, size: 72),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Tag(icon: Icons.category, text: meal.category),
                      _Tag(icon: Icons.public, text: meal.area),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const _SectionTitle(title: 'Состојки'),
                  const SizedBox(height: 8),
                  ...meal.ingredients.entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle, size: 18, color: Color(0xFFE66B45)),
                          const SizedBox(width: 10),
                          Expanded(child: Text(entry.key)),
                          if (entry.value.isNotEmpty)
                            Text(entry.value, style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SectionTitle(title: 'Инструкции'),
                  const SizedBox(height: 10),
                  Text(
                    meal.instructions.isEmpty ? 'Нема достапни инструкции.' : meal.instructions,
                    style: const TextStyle(fontSize: 15, height: 1.6),
                    textAlign: TextAlign.justify,
                  ),
                  if (meal.youtube.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _openYoutube(meal.youtube),
                        icon: const Icon(Icons.play_circle_fill),
                        label: const Text('Погледни на YouTube'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Tag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Chip(
      avatar: Icon(icon, size: 17),
      label: Text(text),
      backgroundColor: const Color(0xFFFFE9DF),
      side: BorderSide.none,
    );
  }
}
