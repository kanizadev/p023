import 'package:p023/core/network/connectivity_service.dart';
import 'package:p023/core/utils/date_utils.dart';
import 'package:p023/data/datasources/local/cache_service.dart';
import 'package:p023/data/datasources/remote/supabase_meal_datasource.dart';
import 'package:p023/data/models/meal_item_model.dart';
import 'package:p023/data/models/meal_model.dart';
import 'package:p023/domain/entities/meal.dart';
import 'package:p023/domain/repositories/meal_repository.dart';

class MealRepositoryImpl implements MealRepository {
  MealRepositoryImpl(
    this._datasource,
    this._cacheService,
    this._connectivity,
  );

  final SupabaseMealDatasource _datasource;
  final CacheService _cacheService;
  final ConnectivityService _connectivity;

  @override
  Future<Meal> createMeal(Meal meal) async {
    final model = MealModel(
      id: meal.id,
      userId: meal.userId,
      imageUrl: meal.imageUrl,
      mealType: meal.mealType,
      totalCalories: meal.totalCalories,
      totalProtein: meal.totalProtein,
      totalCarbs: meal.totalCarbs,
      totalFat: meal.totalFat,
      createdAt: meal.createdAt,
    );
    final items = meal.items
        .map((e) => MealItemModel(
              id: e.id,
              foodName: e.foodName,
              grams: e.grams,
              calories: e.calories,
              protein: e.protein,
              carbs: e.carbs,
              fat: e.fat,
            ))
        .toList();
    final result = await _datasource.createMeal(model, items);
    return result.toEntity();
  }

  @override
  Future<Meal> updateMeal(Meal meal) async {
    final model = MealModel(
      id: meal.id,
      userId: meal.userId,
      imageUrl: meal.imageUrl,
      mealType: meal.mealType,
      totalCalories: meal.totalCalories,
      totalProtein: meal.totalProtein,
      totalCarbs: meal.totalCarbs,
      totalFat: meal.totalFat,
      createdAt: meal.createdAt,
    );
    final items = meal.items
        .map((e) => MealItemModel(
              id: e.id,
              foodName: e.foodName,
              grams: e.grams,
              calories: e.calories,
              protein: e.protein,
              carbs: e.carbs,
              fat: e.fat,
            ))
        .toList();
    final result = await _datasource.updateMeal(model, items);
    return result.toEntity();
  }

  @override
  Future<void> deleteMeal(String mealId) => _datasource.deleteMeal(mealId);

  @override
  Future<Meal?> getMeal(String mealId) async {
    final result = await _datasource.getMeal(mealId);
    return result.toEntity();
  }

  @override
  Future<List<Meal>> getMeals({
    required String userId,
    DateTime? start,
    DateTime? end,
    String? mealType,
    String? searchQuery,
    int page = 0,
    int pageSize = 20,
  }) async {
    final online = await _connectivity.isOnline;
    if (!online) {
      final cached = _cacheService.getCachedMeals(userId);
      if (cached != null) {
        return cached.map((e) => MealModel.fromJson(e).toEntity()).toList();
      }
    }

    final results = await _datasource.getMeals(
      userId: userId,
      start: start,
      end: end,
      mealType: mealType,
      searchQuery: searchQuery,
      page: page,
      pageSize: pageSize,
    );

    if (page == 0) {
      await _cacheService.cacheMeals(
        userId,
        results.map((e) => e.toJson()).toList(),
      );
    }

    return results.map((e) => e.toEntity()).toList();
  }

  @override
  Future<String> uploadMealImage(String userId, String filePath) =>
      _datasource.uploadMealImage(userId, filePath);

  @override
  Future<double> getTotalCaloriesForDay(String userId, DateTime date) =>
      _datasource.getTotalCaloriesForDay(userId, date);

  @override
  Future<Map<String, double>> getDailyMacros(String userId, DateTime date) =>
      _datasource.getDailyMacros(userId, date);

  @override
  Future<Map<DateTime, double>> getWeeklyCalories(
    String userId,
    DateTime weekStart,
  ) {
    final end = AppDateUtils.endOfWeek(weekStart);
    return _datasource.getCaloriesInRange(userId, weekStart, end);
  }

  @override
  Future<Map<DateTime, double>> getMonthlyCalories(
    String userId,
    DateTime month,
  ) {
    final start = AppDateUtils.startOfMonth(month);
    final end = AppDateUtils.endOfMonth(month);
    return _datasource.getCaloriesInRange(userId, start, end);
  }
}
