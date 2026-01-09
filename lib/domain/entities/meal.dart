import 'package:equatable/equatable.dart';

/// Represents a meal entity in the domain layer.
/// This is a plain Dart object that remains independent of any storage or networking logic.
class Meal extends Equatable {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnailUrl;
  final String? youtubeUrl;
  final List<Ingredient> ingredients;

  const Meal({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnailUrl,
    this.youtubeUrl,
    required this.ingredients,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        area,
        instructions,
        thumbnailUrl,
        youtubeUrl,
        ingredients,
      ];
}

/// Represents an ingredient entity in the domain layer.
class Ingredient extends Equatable {
  final String name;
  final String measure;

  const Ingredient({
    required this.name,
    required this.measure,
  });

  @override
  List<Object?> get props => [name, measure];
}
