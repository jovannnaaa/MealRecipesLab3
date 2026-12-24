class MealDetails {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final String youtube;
  final Map<String, String> ingredients;
  final List<String> steps;

  const MealDetails({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.youtube,
    required this.ingredients,
    required this.steps,
  });

  factory MealDetails.fromJson(Map<String, dynamic> data) {
    final ingredients = <String, String>{};

    for (var i = 1; i <= 20; i++) {
      final ingredient = (data['strIngredient$i'] ?? '').toString().trim();
      final measure = (data['strMeasure$i'] ?? '').toString().trim();

      if (ingredient.isNotEmpty) {
        ingredients[ingredient] = measure;
      }
    }

    final instructions = (data['strInstructions'] ?? '').toString().trim();

    return MealDetails(
      id: (data['idMeal'] ?? '').toString(),
      name: (data['strMeal'] ?? '').toString(),
      category: (data['strCategory'] ?? '').toString(),
      area: (data['strArea'] ?? '').toString(),
      instructions: instructions,
      thumbnail: (data['strMealThumb'] ?? '').toString(),
      youtube: (data['strYoutube'] ?? '').toString(),
      ingredients: ingredients,
      steps: _parseSteps(instructions),
    );
  }

  static List<String> _parseSteps(String instructions) {
    return instructions
        .replaceAll('\r\n', '\n')
        .split(RegExp(r'\n+|(?<=[.!?])\s+(?=[A-Z])'))
        .map((step) => step.trim())
        .where((step) => step.isNotEmpty)
        .toList();
  }
}
