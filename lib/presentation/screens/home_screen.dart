import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/meal_providers.dart';
import '../widgets/meal_card.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/meal.dart';

/// Main landing screen managing global state for searching, filtering, and sorting.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Debounces search input to prevent excessive API calls on every keystroke.
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(searchQueryProvider.notifier).state = query;
    });
  }

  void _clearFilters() {
    _searchController.clear();
    ref.read(searchQueryProvider.notifier).state = '';
    ref.read(selectedCategoryProvider.notifier).state = null;
    ref.read(selectedAreaProvider.notifier).state = null;
  }

  @override
  Widget build(BuildContext context) {
    final mealsAsync = ref.watch(mealsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final areasAsync = ref.watch(areasProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final selectedArea = ref.watch(selectedAreaProvider);
    final viewMode = ref.watch(viewModeProvider);
    final filterCount = ref.watch(activeFilterCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        leading: filterCount > 0
            ? Center(
                child: Badge(
                  label: Text(filterCount.toString()),
                  child: IconButton(
                    icon: const Icon(Icons.filter_list_off),
                    onPressed: _clearFilters,
                  ),
                ),
              )
            : null,
        actions: [
          IconButton(
            icon: Icon(viewMode == ViewMode.grid ? Icons.view_list : Icons.grid_view),
            onPressed: () => ref.read(viewModeProvider.notifier).state = 
                viewMode == ViewMode.grid ? ViewMode.list : ViewMode.grid,
          ),
          PopupMenuButton<SortOrder>(
            icon: const Icon(Icons.sort),
            onSelected: (order) => ref.read(sortOrderProvider.notifier).state = order,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: SortOrder.nameAsc,
                child: Text(AppConstants.sortNameAsc),
              ),
              const PopupMenuItem(
                value: SortOrder.nameDesc,
                child: Text(AppConstants.sortNameDesc),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () => context.push('/favorites'),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterSection(categoriesAsync, areasAsync, selectedCategory, selectedArea),
          const SizedBox(height: 8),
          Expanded(
            child: mealsAsync.when(
              data: (meals) => _buildMealList(meals, viewMode),
              loading: () => _buildShimmer(viewMode),
              error: (err, stack) => Center(child: Text('${AppConstants.errorPrefix}$err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: AppConstants.searchHint,
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: AppColors.white,
        ),
      ),
    );
  }

  Widget _buildFilterSection(
    AsyncValue<dynamic> categoriesAsync,
    AsyncValue<List<String>> areasAsync,
    String? selectedCategory,
    String? selectedArea,
  ) {
    return Column(
      children: [
        SizedBox(
          height: 40,
          child: categoriesAsync.when(
            data: (categories) => ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: categories.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildChip(
                    AppConstants.allFilter,
                    selectedCategory == null,
                    (selected) {
                      if (selected) ref.read(selectedCategoryProvider.notifier).state = null;
                    },
                  );
                }
                final category = categories[index - 1].name;
                return _buildChip(
                  category,
                  selectedCategory == category,
                  (selected) {
                    ref.read(selectedCategoryProvider.notifier).state = selected ? category : null;
                  },
                );
              },
            ),
            loading: () => _buildChipShimmer(),
            error: (err, stack) => const SizedBox(),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: areasAsync.when(
            data: (areas) => ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: areas.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildChip(
                    AppConstants.allFilter,
                    selectedArea == null,
                    (selected) {
                      if (selected) ref.read(selectedAreaProvider.notifier).state = null;
                    },
                  );
                }
                final area = areas[index - 1];
                return _buildChip(
                  area,
                  selectedArea == area,
                  (selected) {
                    ref.read(selectedAreaProvider.notifier).state = selected ? area : null;
                  },
                );
              },
            ),
            loading: () => _buildChipShimmer(),
            error: (err, stack) => const SizedBox(),
          ),
        ),
      ],
    );
  }

  Widget _buildChip(String label, bool isSelected, Function(bool) onSelected) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: onSelected,
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.black : AppColors.text,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildMealList(List<Meal> meals, ViewMode viewMode) {
    if (meals.isEmpty) {
      return const Center(child: Text(AppConstants.noRecipesFound));
    }

    if (viewMode == ViewMode.grid) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: meals.length,
        itemBuilder: (context, index) => MealCard(meal: meals[index], viewMode: viewMode),
      );
    } else {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: meals.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: MealCard(meal: meals[index], viewMode: viewMode),
        ),
      );
    }
  }

  /// Shimmer loading state for meal cards.
  Widget _buildShimmer(ViewMode viewMode) {
    return Shimmer.fromColors(
      baseColor: AppColors.grey300,
      highlightColor: AppColors.grey100,
      child: viewMode == ViewMode.grid
          ? GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: 6,
              itemBuilder: (context, index) => Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 6,
              itemBuilder: (context, index) => Container(
                height: 100,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
    );
  }

  /// Shimmer loading state for horizontal filter chips.
  Widget _buildChipShimmer() {
    return Shimmer.fromColors(
      baseColor: AppColors.grey300,
      highlightColor: AppColors.grey100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: 10,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Container(
            width: 80,
            height: 32,
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ),
    );
  }
}
