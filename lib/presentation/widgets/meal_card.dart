import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../domain/entities/meal.dart';
import '../../core/theme/app_colors.dart';
import '../providers/meal_providers.dart';
import 'favorite_button.dart';

/// A reusable card component representing a meal.
class MealCard extends ConsumerWidget {
  final Meal meal;
  final ViewMode viewMode;

  const MealCard({
    super.key,
    required this.meal,
    required this.viewMode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.any((m) => m.id == meal.id);

    return GestureDetector(
      onTap: () => context.push('/detail/${meal.id}'),
      child: Hero(
        tag: 'meal-${meal.id}',
        child: Card(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 2,
          color: AppColors.white,
          child: Stack(
            children: [
              viewMode == ViewMode.grid ? _buildGridContent() : _buildListContent(),
              Positioned(
                top: 8,
                right: 8,
                child: FavoriteButton(
                  isFavorite: isFavorite,
                  radius: 18,
                  onToggle: () {
                    ref.read(favoritesProvider.notifier).toggleFavorite(meal);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _buildImage()),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                meal.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.text),
              ),
              const SizedBox(height: 4),
              Text(
                [if (meal.category.isNotEmpty) meal.category, if (meal.area.isNotEmpty) meal.area].join(' | '),
                style: TextStyle(fontSize: 12, color: AppColors.grey600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildListContent() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 120, child: _buildImage()),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    meal.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.text),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    [if (meal.category.isNotEmpty) meal.category, if (meal.area.isNotEmpty) meal.area].join(' • '),
                    style: TextStyle(fontSize: 14, color: AppColors.grey600),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    return CachedNetworkImage(
      imageUrl: meal.thumbnailUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => Shimmer.fromColors(
        baseColor: AppColors.grey300,
        highlightColor: AppColors.grey100,
        child: Container(color: AppColors.white),
      ),
      errorWidget: (context, url, error) => const Icon(Icons.error),
    );
  }
}
