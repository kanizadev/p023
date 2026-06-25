import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/core/config/app_config.dart';
import 'package:p023/data/datasources/remote/fatsecret_api_service.dart';
import 'package:p023/data/repositories/fatsecret_repository_impl.dart';
import 'package:p023/domain/entities/fatsecret_food.dart';
import 'package:p023/domain/entities/meal.dart';
import 'package:p023/domain/entities/meal_item.dart';
import 'package:p023/domain/repositories/fatsecret_repository.dart';
import 'package:p023/features/dashboard/providers/dashboard_provider.dart';
import 'package:p023/shared/providers/providers.dart';
import 'package:uuid/uuid.dart';

final fatSecretApiServiceProvider = Provider<FatSecretApiService>((ref) {
  return FatSecretApiService();
});

final fatSecretRepositoryProvider = Provider<FatSecretRepository>((ref) {
  return FatSecretRepositoryImpl(ref.watch(fatSecretApiServiceProvider));
});

class FoodSearchState {
  const FoodSearchState({
    this.query = '',
    this.results = const [],
    this.selectedFood,
    this.selectedServing,
    this.servings = 1,
    this.isSearching = false,
    this.isLoadingFood = false,
    this.isSaving = false,
    this.error,
    this.mealType = 'lunch',
  });

  final String query;
  final List<FatSecretFood> results;
  final FatSecretFood? selectedFood;
  final FatSecretServing? selectedServing;
  final double servings;
  final bool isSearching;
  final bool isLoadingFood;
  final bool isSaving;
  final String? error;
  final String mealType;

  bool get isConfigured =>
      AppConfig.isFatSecretConfigured || AppConfig.isSupabaseConfigured;

  MealItem? get previewItem {
    final food = selectedFood;
    final serving = selectedServing;
    if (food == null || serving == null) return null;

    final multiplier = servings;
    return MealItem(
      foodName: food.displayName,
      grams: serving.grams * multiplier,
      calories: serving.calories * multiplier,
      protein: serving.protein * multiplier,
      carbs: serving.carbs * multiplier,
      fat: serving.fat * multiplier,
    );
  }

  FoodSearchState copyWith({
    String? query,
    List<FatSecretFood>? results,
    FatSecretFood? selectedFood,
    FatSecretServing? selectedServing,
    double? servings,
    bool? isSearching,
    bool? isLoadingFood,
    bool? isSaving,
    String? error,
    String? mealType,
    bool clearSelectedFood = false,
    bool clearError = false,
  }) {
    return FoodSearchState(
      query: query ?? this.query,
      results: results ?? this.results,
      selectedFood:
          clearSelectedFood ? null : (selectedFood ?? this.selectedFood),
      selectedServing: clearSelectedFood
          ? null
          : (selectedServing ?? this.selectedServing),
      servings: servings ?? this.servings,
      isSearching: isSearching ?? this.isSearching,
      isLoadingFood: isLoadingFood ?? this.isLoadingFood,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
      mealType: mealType ?? this.mealType,
    );
  }
}

class FoodSearchNotifier extends StateNotifier<FoodSearchState> {
  FoodSearchNotifier(this.ref) : super(const FoodSearchState());

  final Ref ref;

  void setQuery(String query) {
    state = state.copyWith(query: query, clearError: true);
  }

  void setMealType(String mealType) {
    state = state.copyWith(mealType: mealType);
  }

  void setServings(double servings) {
    if (servings <= 0) return;
    state = state.copyWith(servings: servings);
  }

  Future<void> search() async {
    final query = state.query.trim();
    if (query.isEmpty) return;

    state = state.copyWith(
      isSearching: true,
      clearError: true,
      clearSelectedFood: true,
      results: [],
    );

    try {
      final results =
          await ref.read(fatSecretRepositoryProvider).searchFoods(query);
      state = state.copyWith(results: results, isSearching: false);
    } catch (e) {
      state = state.copyWith(
        isSearching: false,
        error: e.toString().replaceFirst('FatSecretException: ', ''),
      );
    }
  }

  Future<void> selectFood(FatSecretFood food) async {
    state = state.copyWith(
      isLoadingFood: true,
      clearError: true,
      clearSelectedFood: true,
    );

    try {
      final detailed =
          await ref.read(fatSecretRepositoryProvider).getFood(food.foodId);
      final defaultServing = detailed.defaultServing;
      state = state.copyWith(
        selectedFood: detailed,
        selectedServing: defaultServing,
        servings: 1,
        isLoadingFood: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingFood: false,
        error: e.toString().replaceFirst('FatSecretException: ', ''),
      );
    }
  }

  void selectServing(FatSecretServing serving) {
    state = state.copyWith(selectedServing: serving);
  }

  void clearSelection() {
    state = state.copyWith(clearSelectedFood: true);
  }

  Future<bool> saveMeal() async {
    final item = state.previewItem;
    if (item == null) return false;

    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final userId = ref.read(currentUserIdProvider);
      final meal = Meal(
        id: const Uuid().v4(),
        userId: userId,
        mealType: state.mealType,
        totalCalories: item.calories,
        totalProtein: item.protein,
        totalCarbs: item.carbs,
        totalFat: item.fat,
        createdAt: DateTime.now(),
        items: [item],
      );

      await ref.read(mealRepositoryProvider).createMeal(meal);
      ref.invalidate(dashboardProvider);
      state = state.copyWith(isSaving: false, clearSelectedFood: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: e.toString(),
      );
      return false;
    }
  }
}

final foodSearchProvider =
    StateNotifierProvider<FoodSearchNotifier, FoodSearchState>((ref) {
  return FoodSearchNotifier(ref);
});
