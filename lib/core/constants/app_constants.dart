/// Centralized storage for application-wide string constants.
///
class AppConstants {
  static const String appName = 'Meal App';
  
  // Search & Filtering
  static const String searchHint = 'Search for recipes...';
  static const String noRecipesFound = 'No recipes found. Try searching for something else!';
  static const String allFilter = 'All';
  
  // Screen Titles
  static const String categoriesTitle = 'Categories';
  static const String areasTitle = 'Cuisines';
  static const String favoritesTitle = 'My Favorites';
  static const String overviewTitle = 'Overview';
  static const String ingredientsTitle = 'Ingredients';
  static const String instructionsTitle = 'Instructions';
  static const String videoTutorialTitle = 'Video Tutorial';
  static const String aboutRecipeTitle = 'About this recipe';
  static const String splashTitle = 'Meal App';

  // Sorting
  static const String sortNameAsc = 'Name (A-Z)';
  static const String sortNameDesc = 'Name (Z-A)';

  // Error Messages
  static const String errorLoadingDetails = 'Error loading meal details';
  static const String mealNotFound = 'Meal not found';
  static const String retry = 'Retry';
  static const String errorPrefix = 'Error: ';

  // Empty States
  static const String noFavoritesYet = 'No favorites yet.';
  static const String addFavoritesHint = 'Try adding some from the home screen!';

  // Dynamic Content Templates
  static const String recipeDescriptionPrefix = 'This is a delicious ';
  static const String recipeDescriptionRegion = ' from the ';
  static const String recipeDescriptionSuffix = '. It features a unique blend of ingredients and traditional cooking techniques.';
}
