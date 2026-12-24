class Meal {
  final String id;
  final String name;
  final String thumbnail;

  const Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
  });

  factory Meal.fromJson(Map<String, dynamic> data) {
    return Meal(
      id: (data['idMeal'] ?? '').toString(),
      name: (data['strMeal'] ?? '').toString(),
      thumbnail: (data['strMealThumb'] ?? '').toString(),
    );
  }
}
