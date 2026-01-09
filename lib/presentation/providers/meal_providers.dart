import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive/hive.dart';
import 'package:dio/dio.dart';
import '../../data/models/meal_model.dart';
import '../../data/repositories/meal_repository_impl.dart';
import '../../domain/entities/meal.dart';
import '../../domain/repositories/meal_repository.dart';
import '../../core/network/logger_interceptor.dart';

import '../../core/constants/api_constants.dart';

/// Central Dio instance with global configuration for timeouts and logging.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
  
  dio.interceptors.add(LoggerInterceptor());
  return dio;
});

final favoritesBoxProvider = Provider((ref) => Hive.box<MealModel>('favorites'));
final cachedMealsBoxProvider = Provider((ref) => Hive.box<MealModel>('cached_meals'));

/// Global repository provider injecting dependencies for data access.
final mealRepositoryProvider = Provider<MealRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final favBox = ref.watch(favoritesBoxProvider);
  final cacheBox = ref.watch(cachedMealsBoxProvider);
  return MealRepositoryImpl(
    dio: dio, 
    favoritesBox: favBox, 
    cachedMealsBox: cacheBox,
  );
});

// Navigation & State Management
final searchQueryProvider = StateProvider<String>((ref) => '');

enum ViewMode { grid, list }
final viewModeProvider = StateProvider<ViewMode>((ref) => ViewMode.grid);

enum SortOrder { nameAsc, nameDesc }
final sortOrderProvider = StateProvider<SortOrder>((ref) => SortOrder.nameAsc);

final selectedCategoryProvider = StateProvider<String?>((ref) => null);
final selectedAreaProvider = StateProvider<String?>((ref) => null);

/// Reactive meal query provider that handles search, filtering, and sorting logic.
/// Logic is decentralized from the UI to keep widgets lean.
final mealsProvider = FutureProvider<List<Meal>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final category = ref.watch(selectedCategoryProvider);
  final area = ref.watch(selectedAreaProvider);
  final sortOrder = ref.watch(sortOrderProvider);
  final repository = ref.watch(mealRepositoryProvider);
  
  List<Meal> meals = [];
  
  if (query.isNotEmpty) {
    meals = await repository.searchMeals(query);
    // Apply local filters since Search API returns full objects but lacks server-side category/area filtering
    if (category != null) {
      meals = meals.where((m) => m.category == category).toList();
    }
    if (area != null) {
      meals = meals.where((m) => m.area == area).toList();
    }
  } else if (category != null && area != null) {
    // Intersect category and area results as the API only supports one filter parameter at a time
    final catMeals = await repository.getMealsByCategory(category);
    final areaMeals = await repository.getMealsByArea(area);
    
    final catIds = catMeals.map((m) => m.id).toSet();
    meals = areaMeals.where((m) => catIds.contains(m.id)).map((m) {
      if (m is MealModel) {
        return m.copyWith(category: category, area: area);
      }
      return m;
    }).toList();
  } else if (category != null) {
    meals = await repository.getMealsByCategory(category);
  } else if (area != null) {
    meals = await repository.getMealsByArea(area);
  } else {
    // Default Home Screen listing
    meals = await repository.searchMeals('');
  }

  // Final alphabetical sorting - Case-insensitive for cross-platform consistency
  meals.sort((a, b) {
    if (sortOrder == SortOrder.nameAsc) {
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    } else {
      return b.name.toLowerCase().compareTo(a.name.toLowerCase());
    }
  });

  return meals;
});

final categoriesProvider = FutureProvider((ref) => ref.watch(mealRepositoryProvider).getCategories());
final areasProvider = FutureProvider((ref) => ref.watch(mealRepositoryProvider).getAreas());

/// Derives the number of active filters for UI badges.
final activeFilterCountProvider = Provider<int>((ref) {
  int count = 0;
  if (ref.watch(searchQueryProvider).isNotEmpty) count++;
  if (ref.watch(selectedCategoryProvider) != null) count++;
  if (ref.watch(selectedAreaProvider) != null) count++;
  return count;
});

final mealDetailsProvider = FutureProvider.family<Meal?, String>((ref, id) {
  return ref.watch(mealRepositoryProvider).getMealDetails(id);
});

/// Manages favorite state with optimistic updates to the UI.
class FavoritesNotifier extends StateNotifier<List<Meal>> {
  final MealRepository _repository;

  FavoritesNotifier(this._repository) : super([]) {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    state = await _repository.getFavorites();
  }

  Future<void> toggleFavorite(Meal meal) async {
    await _repository.toggleFavorite(meal);
    await _loadFavorites();
  }

  bool isFavorite(String id) {
    return state.any((m) => m.id == id);
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<Meal>>((ref) {
  return FavoritesNotifier(ref.watch(mealRepositoryProvider));
});
