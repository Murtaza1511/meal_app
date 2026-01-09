// ignore_for_file: overridden_fields
import 'package:hive/hive.dart';
import '../../domain/entities/meal.dart';

part 'meal_model.g.dart';

/// Data model for meals bridging the network (JSON) and local storage (Hive) layers.
/// Inherits from [Meal] entity to maintain domain purity while adding serialization logic.
@HiveType(typeId: 0)
class MealModel extends Meal {
  @override
  @HiveField(0)
  final String id;
  
  @override
  @HiveField(1)
  final String name;
  
  @override
  @HiveField(2)
  final String category;
  
  @override
  @HiveField(3)
  final String area;
  
  @override
  @HiveField(4)
  final String instructions;
  
  @override
  @HiveField(5)
  final String thumbnailUrl;
  
  @override
  @HiveField(6)
  final String? youtubeUrl;
  
  @HiveField(7)
  final List<IngredientModel> ingredientModels;

  const MealModel({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnailUrl,
    required this.ingredientModels,
    this.youtubeUrl,
  }) : super(
          id: id,
          name: name,
          category: category,
          area: area,
          instructions: instructions,
          thumbnailUrl: thumbnailUrl,
          youtubeUrl: youtubeUrl,
          ingredients: ingredientModels,
        );

  /// Mapping from Entity to Model for local persistence.
  factory MealModel.fromEntity(Meal meal) {
    return MealModel(
      id: meal.id,
      name: meal.name,
      category: meal.category,
      area: meal.area,
      instructions: meal.instructions,
      thumbnailUrl: meal.thumbnailUrl,
      youtubeUrl: meal.youtubeUrl,
      ingredientModels: meal.ingredients
          .map((i) => IngredientModel(name: i.name, measure: i.measure))
          .toList(),
    );
  }

  /// Parses raw JSON from TheMealDB API.
  /// Handles the peculiar flattened ingredient/measure structure of the API.
  factory MealModel.fromJson(Map<String, dynamic> json) {
    final ingredients = <IngredientModel>[];
    for (var i = 1; i <= 20; i++) {
      final name = json['strIngredient$i'] as String?;
      final measure = json['strMeasure$i'] as String?;
      if (name != null && name.trim().isNotEmpty) {
        ingredients.add(IngredientModel(
          name: name,
          measure: measure ?? '',
        ));
      }
    }

    return MealModel(
      id: json['idMeal'] as String,
      name: json['strMeal'] as String,
      category: json['strCategory'] as String? ?? '',
      area: json['strArea'] as String? ?? '',
      instructions: json['strInstructions'] as String? ?? '',
      thumbnailUrl: json['strMealThumb'] as String? ?? '',
      youtubeUrl: json['strYoutube'] as String?,
      ingredientModels: ingredients,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idMeal': id,
      'strMeal': name,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strMealThumb': thumbnailUrl,
      'strYoutube': youtubeUrl,
    };
  }

  MealModel copyWith({
    String? category,
    String? area,
  }) {
    return MealModel(
      id: id,
      name: name,
      category: category ?? this.category,
      area: area ?? this.area,
      instructions: instructions,
      thumbnailUrl: thumbnailUrl,
      ingredientModels: ingredientModels,
      youtubeUrl: youtubeUrl,
    );
  }
}

/// Lightweight data model for ingredients with Hive support.
@HiveType(typeId: 1)
class IngredientModel extends Ingredient {
  @override
  @HiveField(0)
  final String name;
  
  @override
  @HiveField(1)
  final String measure;

  const IngredientModel({
    required this.name,
    required this.measure,
  }) : super(name: name, measure: measure);
}
