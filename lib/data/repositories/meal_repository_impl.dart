import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import '../../domain/entities/meal.dart';
import '../../domain/repositories/meal_repository.dart';
import '../models/meal_model.dart';
import '../models/category_model.dart';
import '../../core/constants/api_constants.dart';

/// Concrete implementation of [MealRepository] using Dio for networking 
/// and Hive for local persistence/caching.
class MealRepositoryImpl implements MealRepository {
  final Dio _dio;
  final Box<MealModel> _favoritesBox;
  final Box<MealModel> _cachedMealsBox;

  MealRepositoryImpl({
    required Dio dio,
    required Box<MealModel> favoritesBox,
    required Box<MealModel> cachedMealsBox,
  })  : _dio = dio,
        _favoritesBox = favoritesBox,
        _cachedMealsBox = cachedMealsBox;

  @override
  Future<List<Meal>> searchMeals(String query) async {
    try {
      final response = await _dio.get(
        ApiConstants.search, 
        queryParameters: {ApiConstants.querySearch: query},
      );
      final meals = response.data['meals'] as List?;
      return (meals ?? []).map((m) => MealModel.fromJson(m)).toList();
    } on DioException catch (e) {
      throw Exception('Network error during search: ${e.message}');
    }
  }

  @override
  Future<Meal?> getMealDetails(String id) async {
    try {
      final response = await _dio.get(
        ApiConstants.lookup, 
        queryParameters: {ApiConstants.queryLookup: id},
      );
      final meals = response.data['meals'] as List?;
      if (meals == null || meals.isEmpty) return null;
      
      final model = MealModel.fromJson(meals.first);
      // Persist to cache for offline availability on DetailScreen
      await _cachedMealsBox.put(id, model);
      return model;
    } on DioException catch (_) {
      // Fallback to local cache if network is unreachable
      return _cachedMealsBox.get(id);
    } catch (_) {
      return _cachedMealsBox.get(id);
    }
  }

  @override
  Future<List<Meal>> getMealsByCategory(String category) async {
    try {
      final response = await _dio.get(
        ApiConstants.filter, 
        queryParameters: {ApiConstants.queryCategory: category},
      );
      final meals = response.data['meals'] as List?;
      return (meals ?? []).map((m) {
        // Normalizing category data as filter endpoints return truncated objects
        return MealModel.fromJson(m).copyWith(category: category);
      }).toList();
    } on DioException catch (e) {
      throw Exception('Failed to fetch category $category: ${e.message}');
    }
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _dio.get(ApiConstants.categories);
      final categories = response.data['categories'] as List?;
      return (categories ?? []).map((c) => CategoryModel.fromJson(c)).toList();
    } on DioException catch (e) {
      throw Exception('Failed to fetch categories: ${e.message}');
    }
  }

  @override
  Future<List<String>> getAreas() async {
    try {
      final response = await _dio.get(
        ApiConstants.list, 
        queryParameters: {ApiConstants.queryArea: ApiConstants.listValue},
      );
      final areas = response.data['meals'] as List?;
      return (areas ?? []).map((a) => a['strArea'] as String).toList();
    } on DioException catch (e) {
      throw Exception('Failed to fetch regions: ${e.message}');
    }
  }

  @override
  Future<List<Meal>> getMealsByArea(String area) async {
    try {
      final response = await _dio.get(
        ApiConstants.filter, 
        queryParameters: {ApiConstants.queryArea: area},
      );
      final meals = response.data['meals'] as List?;
      return (meals ?? []).map((m) {
        // Normalizing region data for consistency
        return MealModel.fromJson(m).copyWith(area: area);
      }).toList();
    } on DioException catch (e) {
      throw Exception('Failed to fetch region $area: ${e.message}');
    }
  }

  @override
  Future<List<Meal>> getFavorites() async {
    return _favoritesBox.values.toList();
  }

  @override
  Future<void> toggleFavorite(Meal meal) async {
    if (_favoritesBox.containsKey(meal.id)) {
      await _favoritesBox.delete(meal.id);
    } else {
      final model = meal is MealModel ? meal : MealModel.fromEntity(meal);
      await _favoritesBox.put(meal.id, model);
    }
  }

  @override
  Future<bool> isFavorite(String id) async {
    return _favoritesBox.containsKey(id);
  }
}
