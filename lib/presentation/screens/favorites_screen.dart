import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/meal_providers.dart';
import '../widgets/meal_card.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

/// Renders a list of meals saved locally by the user.
/// Synchronizes with the global favorites state for real-time updates.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.favoritesTitle),
      ),
      body: favorites.isEmpty
          ? _buildEmptyState()
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: favorites.length,
              itemBuilder: (context, index) => MealCard(
                meal: favorites[index], 
                viewMode: ViewMode.grid,
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 64, color: AppColors.grey400),
          const SizedBox(height: 16),
          Text(
            AppConstants.noFavoritesYet,
            style: TextStyle(fontSize: 18, color: AppColors.grey600),
          ),
          const SizedBox(height: 8),
          Text(
            AppConstants.addFavoritesHint,
            style: TextStyle(fontSize: 14, color: AppColors.grey500),
          ),
        ],
      ),
    );
  }
}
