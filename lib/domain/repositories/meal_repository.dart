import '../entities/meal.dart';
import '../../data/models/category_model.dart';

/// Abstract definition for fetching and persisting meal data.
/// Decouples the domain layer from specific data sources (API/Local DB).
abstract class MealRepository {
  Future<List<Meal>> searchMeals(String query);
  
  /// Fetches full meal details. Returns null if not found.
  Future<Meal?> getMealDetails(String id);
  
  Future<List<Meal>> getMealsByCategory(String category);
  
  Future<List<CategoryModel>> getCategories();
  
  Future<List<String>> getAreas();
  
  Future<List<Meal>> getMealsByArea(String area);
  
  // Persistence operations for user favorites.
  Future<List<Meal>> getFavorites();
  
  Future<void> toggleFavorite(Meal meal);
  
  Future<bool> isFavorite(String id);
}
