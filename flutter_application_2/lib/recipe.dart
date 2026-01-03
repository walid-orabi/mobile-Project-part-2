class Recipe {
  final String? id; // MongoDB _id
  final String title;
  final String description;
  final String ingredients; // as multi-line text
  final String steps; // as multi-line text

  Recipe({
    this.id,
    required this.title,
    required this.description,
    required this.ingredients,
    required this.steps,
  });

  // Create Recipe from JSON
  factory Recipe.fromJson(Map<String, dynamic> json) {
    // Parse MongoDB _id which can be in different formats
    String? parsedId;
    if (json['_id'] != null) {
      if (json['_id'] is Map && json['_id']['\$oid'] != null) {
        parsedId = json['_id']['\$oid'].toString();
      } else {
        parsedId = json['_id'].toString();
      }
    }

    return Recipe(
      id: parsedId,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      ingredients: (json['ingredients'] is List)
          ? (json['ingredients'] as List).map((e) => e.toString()).join('\n')
          : (json['ingredients']?.toString() ?? ''),
      steps: json['steps']?.toString() ?? '',
    );
  }

  // Convert Recipe to JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'ingredients': ingredients.split('\n'),
      'steps': steps,
    };
  }
}
