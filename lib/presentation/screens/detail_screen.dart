import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/meal_providers.dart';
import '../widgets/favorite_button.dart';
import '../../domain/entities/meal.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

/// Renders detailed recipe information including YouTube player, ingredients, and instructions.
class DetailScreen extends ConsumerStatefulWidget {
  final String mealId;
  const DetailScreen({super.key, required this.mealId});

  @override
  ConsumerState<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends ConsumerState<DetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  YoutubePlayerController? _youtubeController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _youtubeController?.dispose();
    super.dispose();
  }

  /// Lazy initialization of the YouTube player to conserve resources.
  void _initYoutube(String? url) {
    if (url != null && _youtubeController == null) {
      final videoId = YoutubePlayer.convertUrlToId(url);
      if (videoId != null) {
        _youtubeController = YoutubePlayerController(
          initialVideoId: videoId,
          flags: const YoutubePlayerFlags(autoPlay: false, mute: false),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mealAsync = ref.watch(mealDetailsProvider(widget.mealId));
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.any((m) => m.id == widget.mealId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: mealAsync.when(
        data: (meal) {
          if (meal == null) return const Center(child: Text(AppConstants.mealNotFound));
          _initYoutube(meal.youtubeUrl);
          return NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: GestureDetector(
                    onTap: () => _showInteractiveImage(context, meal.thumbnailUrl),
                    child: Hero(
                      tag: 'meal-${meal.id}',
                      child: CachedNetworkImage(
                        imageUrl: meal.thumbnailUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: AppColors.grey300,
                          highlightColor: AppColors.grey100,
                          child: Container(color: AppColors.white),
                        ),
                      ),
                    ),
                  ),
                ),
                leading: IconButton(
                  icon: const CircleAvatar(
                    backgroundColor: AppColors.white,
                    child: Icon(Icons.arrow_back, color: AppColors.black),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                actions: [
                  FavoriteButton(
                    isFavorite: isFavorite,
                    onToggle: () => ref.read(favoritesProvider.notifier).toggleFavorite(meal),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal.name,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (meal.category.isNotEmpty) ...[
                            _buildChip(meal.category, AppColors.amber100),
                            const SizedBox(width: 8),
                          ],
                          if (meal.area.isNotEmpty)
                            _buildChip(meal.area, AppColors.grey200),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverAppBarDelegate(
                  TabBar(
                    controller: _tabController,
                    labelColor: AppColors.text,
                    unselectedLabelColor: AppColors.grey,
                    indicatorColor: AppColors.primary,
                    tabs: const [
                      Tab(text: AppConstants.overviewTitle),
                      Tab(text: AppConstants.ingredientsTitle),
                      Tab(text: AppConstants.instructionsTitle),
                    ],
                  ),
                ),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(meal),
                _buildIngredientsTab(meal),
                _buildInstructionsTab(meal),
              ],
            ),
          );
        },
        loading: () => _buildShimmerLoader(),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(AppConstants.errorLoadingDetails),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(mealDetailsProvider(widget.mealId)),
                child: const Text(AppConstants.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Composite shimmer loader reflecting the screen's layout for a smoother entrance.
  Widget _buildShimmerLoader() {
    return Shimmer.fromColors(
      baseColor: AppColors.grey300,
      highlightColor: AppColors.grey100,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 300, color: AppColors.white),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 32, width: 200, color: AppColors.white),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(height: 30, width: 80, decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(20))),
                      const SizedBox(width: 8),
                      Container(height: 30, width: 80, decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(20))),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(height: 48, color: AppColors.white),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: List.generate(5, (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(height: 20, color: AppColors.white),
                )),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(Meal meal) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_youtubeController != null) ...[
            const Text(
              AppConstants.videoTutorialTitle,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: YoutubePlayer(
                controller: _youtubeController!,
                showVideoProgressIndicator: true,
              ),
            ),
            const SizedBox(height: 24),
          ],
          const Text(
            AppConstants.aboutRecipeTitle,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            '${AppConstants.recipeDescriptionPrefix}${meal.category.isNotEmpty ? meal.category : 'recipe'}'
            '${meal.area.isNotEmpty ? '${AppConstants.recipeDescriptionRegion}${meal.area} region' : ''}'
            '${AppConstants.recipeDescriptionSuffix}',
            style: const TextStyle(fontSize: 16, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientsTab(Meal meal) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: meal.ingredients.length,
      itemBuilder: (context, index) {
        final ing = meal.ingredients[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              const Icon(Icons.check_circle_outline, size: 20, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${ing.name} - ${ing.measure}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInstructionsTab(Meal meal) {
    final steps = meal.instructions
        .split(RegExp(r'\r\n|\n|\r'))
        .where((s) => s.trim().isNotEmpty)
        .toList();

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: steps.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: AppColors.primary,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(fontSize: 12, color: AppColors.black, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  steps[index],
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Opens a full-screen interactive viewer for the meal image.
  void _showInteractiveImage(BuildContext context, String imageUrl) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(backgroundColor: AppColors.black, iconTheme: const IconThemeData(color: AppColors.white)),
        body: Container(
          color: AppColors.black,
          child: PhotoView(
            imageProvider: CachedNetworkImageProvider(imageUrl),
            heroAttributes: const PhotoViewHeroAttributes(tag: 'meal-image'),
          ),
        ),
      ),
    ));
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }
}

/// Custom header delegate for pinned TabBar in the detail screen.
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.background,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}
