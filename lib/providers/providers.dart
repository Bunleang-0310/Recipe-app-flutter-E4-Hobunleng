import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/meal.dart';
import '../models/category.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';

// Service Providers
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());
final databaseServiceProvider = Provider<DatabaseService>(
  (ref) => DatabaseService(),
);

// Meals Provider
final mealsProvider = FutureProvider<List<Meal>>((ref) async {
  final apiService = ref.read(apiServiceProvider);
  return apiService.fetchMeals();
});

// Popular Meals Provider
final popularMealsProvider = FutureProvider<List<Meal>>((ref) async {
  final apiService = ref.read(apiServiceProvider);
  return apiService.fetchPopularMeals();
});

// Random Meal Provider
final randomMealProvider = FutureProvider<Meal?>((ref) async {
  final apiService = ref.read(apiServiceProvider);
  return apiService.fetchRandomMeal();
});

// Categories Provider
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final apiService = ref.read(apiServiceProvider);
  return apiService.fetchCategories();
});

// Areas Provider
final areasProvider = FutureProvider<List<String>>((ref) async {
  final apiService = ref.read(apiServiceProvider);
  return apiService.fetchAreas();
});

// Meals by Category Provider
final mealsByCategoryProvider = FutureProvider.family<List<Meal>, String>((
  ref,
  category,
) async {
  final apiService = ref.read(apiServiceProvider);
  return apiService.fetchMealsByCategory(category);
});

// Meals by Area Provider
final mealsByAreaProvider = FutureProvider.family<List<Meal>, String>((
  ref,
  area,
) async {
  final apiService = ref.read(apiServiceProvider);
  return apiService.fetchMealsByArea(area);
});

// Single Meal Provider
final mealByIdProvider = FutureProvider.family<Meal?, String>((ref, id) async {
  final apiService = ref.read(apiServiceProvider);
  return apiService.fetchMealById(id);
});

// Search Meals Provider
final searchMealsProvider = FutureProvider.family<List<Meal>, String>((
  ref,
  query,
) async {
  final apiService = ref.read(apiServiceProvider);
  return apiService.searchMeals(query);
});

// Favorites Provider - StateNotifier for managing favorites state
class FavoritesNotifier extends StateNotifier<AsyncValue<List<Meal>>> {
  final DatabaseService _databaseService;

  FavoritesNotifier(this._databaseService) : super(const AsyncValue.loading()) {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    state = const AsyncValue.loading();
    try {
      final favorites = await _databaseService.getFavorites();
      state = AsyncValue.data(favorites);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> toggleFavorite(Meal meal) async {
    try {
      final result = await _databaseService.toggleFavorite(meal);
      await loadFavorites();
      return result;
    } catch (e) {
      return false;
    }
  }

  Future<bool> isFavorite(String mealId) async {
    return await _databaseService.isFavorite(mealId);
  }
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, AsyncValue<List<Meal>>>((ref) {
      final databaseService = ref.read(databaseServiceProvider);
      return FavoritesNotifier(databaseService);
    });

// Check if specific meal is favorite
final isFavoriteProvider = FutureProvider.family<bool, String>((
  ref,
  mealId,
) async {
  final databaseService = ref.read(databaseServiceProvider);
  return databaseService.isFavorite(mealId);
});

// Selected Category for Explore Screen
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

// Filtered Meals based on selected category
final filteredMealsProvider = FutureProvider<List<Meal>>((ref) async {
  final selectedCategory = ref.watch(selectedCategoryProvider);
  final apiService = ref.read(apiServiceProvider);

  if (selectedCategory == null || selectedCategory.isEmpty) {
    return apiService.fetchMeals();
  }
  return apiService.fetchMealsByCategory(selectedCategory);
});

// Bottom Navigation Index
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);
