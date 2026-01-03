class Meal {
  final String id;
  final String name;
  final String? drinkAlternate;
  final String? category;
  final String? area;
  final String? instructions;
  final String? thumbnail;
  final String? tags;
  final String? youtube;
  final String? source;
  final String? imageSource;
  final String? creativeCommonsConfirmed;
  final String? dateModified;
  final List<String> ingredients;
  final List<String> measures;

  Meal({
    required this.id,
    required this.name,
    this.drinkAlternate,
    this.category,
    this.area,
    this.instructions,
    this.thumbnail,
    this.tags,
    this.youtube,
    this.source,
    this.imageSource,
    this.creativeCommonsConfirmed,
    this.dateModified,
    this.ingredients = const [],
    this.measures = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    List<String> ingredients = [];
    List<String> measures = [];

    // Check if ingredients is an array (new API format)
    if (json['ingredients'] is List) {
      for (var item in json['ingredients']) {
        if (item is Map) {
          String? ingredient = item['ingredient']?.toString();
          String? measure = item['measure']?.toString();
          if (ingredient != null && ingredient.trim().isNotEmpty) {
            ingredients.add(ingredient.trim());
            measures.add(measure?.trim() ?? '');
          }
        }
      }
    } else {
      // Parse ingredients and measures (strIngredient1-20, strMeasure1-20 format)
      for (int i = 1; i <= 20; i++) {
        String? ingredient = json['strIngredient$i'] ?? json['ingredient$i'];
        String? measure = json['strMeasure$i'] ?? json['measure$i'];

        if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
          ingredients.add(ingredient.toString().trim());
          measures.add(measure?.toString().trim() ?? '');
        }
      }
    }

    return Meal(
      id: json['idMeal']?.toString() ?? json['id']?.toString() ?? '',
      name: json['strMeal'] ?? json['meal'] ?? json['name'] ?? '',
      drinkAlternate: json['strDrinkAlternate'] ?? json['drinkAlternate'],
      category: json['strCategory'] ?? json['category'],
      area: json['strArea'] ?? json['area'],
      instructions: json['strInstructions'] ?? json['instructions'],
      thumbnail: json['strMealThumb'] ?? json['mealThumb'] ?? json['thumbnail'],
      tags: json['strTags'] ?? json['tags'],
      youtube: json['strYoutube'] ?? json['youtube'],
      source: json['strSource'] ?? json['source'],
      imageSource: json['strImageSource'] ?? json['imageSource'],
      creativeCommonsConfirmed:
          json['strCreativeCommonsConfirmed'] ??
          json['creativeCommonsConfirmed'],
      dateModified: json['dateModified'],
      ingredients: ingredients,
      measures: measures,
    );
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {
      'idMeal': id,
      'strMeal': name,
      'strDrinkAlternate': drinkAlternate,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strMealThumb': thumbnail,
      'strTags': tags,
      'strYoutube': youtube,
      'strSource': source,
      'strImageSource': imageSource,
      'strCreativeCommonsConfirmed': creativeCommonsConfirmed,
      'dateModified': dateModified,
    };

    for (int i = 0; i < ingredients.length && i < 20; i++) {
      json['strIngredient${i + 1}'] = ingredients[i];
      json['strMeasure${i + 1}'] = i < measures.length ? measures[i] : '';
    }

    return json;
  }

  // For local database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'area': area,
      'instructions': instructions,
      'thumbnail': thumbnail,
      'tags': tags,
      'youtube': youtube,
      'source': source,
      'ingredients': ingredients.join('|||'),
      'measures': measures.join('|||'),
    };
  }

  factory Meal.fromMap(Map<String, dynamic> map) {
    return Meal(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      category: map['category'],
      area: map['area'],
      instructions: map['instructions'],
      thumbnail: map['thumbnail'],
      tags: map['tags'],
      youtube: map['youtube'],
      source: map['source'],
      ingredients: map['ingredients']?.split('|||') ?? [],
      measures: map['measures']?.split('|||') ?? [],
    );
  }
}
