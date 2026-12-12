class Meal {
  final String id;
  final String name;
  final String thumbnail;
  final String category;
  final String area;
  final String instructions;
  final String youtubeUrl;
  final List<String> ingredients;

  const Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.category,
    required this.area,
    required this.instructions,
    required this.youtubeUrl,
    required this.ingredients,
  });

  bool get hasYoutube => youtubeUrl.trim().isNotEmpty;
  bool get hasDetails => ingredients.isNotEmpty;

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <String>[];
    for (int i = 1; i <= 20; i++) {
      final name = json['strIngredient$i'];
      final measure = json['strMeasure$i'];
      if (name != null && name.toString().trim().isNotEmpty) {
        final measureText = (measure ?? '').toString().trim();
        final combined = measureText.isEmpty
            ? name.toString().trim()
            : '$measureText ${name.toString().trim()}';
        ingredients.add(combined.trim());
      }
    }
    return Meal(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] ?? '').toString(),
      thumbnail: (json['strMealThumb'] ?? '').toString(),
      category: (json['strCategory'] ?? '').toString(),
      area: (json['strArea'] ?? '').toString(),
      instructions: (json['strInstructions'] ?? '').toString(),
      youtubeUrl: (json['strYoutube'] ?? '').toString(),
      ingredients: ingredients,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': thumbnail,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strYoutube': youtubeUrl,
      'ingredients': ingredients,
    };
  }

  factory Meal.fromStorage(Map<String, dynamic> json) {
    final rawIngredients = json['ingredients'];
    if (rawIngredients is List) {
      return Meal(
        id: (json['idMeal'] ?? '').toString(),
        name: (json['strMeal'] ?? '').toString(),
        thumbnail: (json['strMealThumb'] ?? '').toString(),
        category: (json['strCategory'] ?? '').toString(),
        area: (json['strArea'] ?? '').toString(),
        instructions: (json['strInstructions'] ?? '').toString(),
        youtubeUrl: (json['strYoutube'] ?? '').toString(),
        ingredients: rawIngredients.map((e) => e.toString()).toList(),
      );
    }
    return Meal.fromJson(json);
  }
}
