class Meal {
  final String id;
  final String name;
  final String thumb;

  Meal({
    required this.id,
    required this.name,
    required this.thumb,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal'],
      name: json['strMeal'],
      thumb: json['strMealThumb'],
    );
  }
}

class MealDetail {
  final String id;
  final String name;
  final String thumb;
  final String instructions;
  final List<String> ingredients;
  final String? youtubeUrl;

  MealDetail({
    required this.id,
    required this.name,
    required this.thumb,
    required this.instructions,
    required this.ingredients,
    this.youtubeUrl,
  });

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    // TheMealDB ги чува состојките во strIngredient1..20
    final ingredients = <String>[];
    for (int i = 1; i <= 20; i++) {
      final ing = json['strIngredient$i'];
      final measure = json['strMeasure$i'];
      if (ing != null && ing.toString().trim().isNotEmpty) {
        final text = measure != null && measure.toString().trim().isNotEmpty
            ? '$ing - $measure'
            : ing.toString();
        ingredients.add(text);
      }
    }

    return MealDetail(
      id: json['idMeal'],
      name: json['strMeal'],
      thumb: json['strMealThumb'],
      instructions: json['strInstructions'] ?? '',
      ingredients: ingredients,
      youtubeUrl: json['strYoutube'],
    );
  }
}
