/// Lightweight model for meal categories as defined by the API.
class CategoryModel {
  final String id;
  final String name;
  final String thumbnailUrl;
  final String description;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.description,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['idCategory'] as String,
      name: json['strCategory'] as String,
      thumbnailUrl: json['strCategoryThumb'] as String,
      description: json['strCategoryDescription'] as String,
    );
  }
}
