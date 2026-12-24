class Category {
  final String id;
  final String name;
  final String thumbnail;
  final String description;

  const Category({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.description,
  });

  factory Category.fromJson(Map<String, dynamic> data) {
    return Category(
      id: (data['idCategory'] ?? '').toString(),
      name: (data['strCategory'] ?? '').toString(),
      thumbnail: (data['strCategoryThumb'] ?? '').toString(),
      description: (data['strCategoryDescription'] ?? '').toString(),
    );
  }
}
