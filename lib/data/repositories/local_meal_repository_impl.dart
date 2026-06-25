import 'package:p023/core/utils/date_utils.dart';
import 'package:p023/data/datasources/local/local_storage_service.dart';
import 'package:p023/data/models/meal_item_model.dart';
import 'package:p023/data/models/meal_model.dart';
import 'package:p023/domain/entities/meal.dart';
import 'package:p023/domain/entities/meal_item.dart';
import 'package:p023/domain/repositories/meal_repository.dart';

class LocalMealRepositoryImpl implements MealRepository {
  LocalMealRepositoryImpl(this._storage, this._userId);

  final LocalStorageService _storage;
  final String Function() _userId;

  @override
  Future<Meal> createMeal(Meal meal) async {
    final result = await _storage.createMeal(_toModel(meal), _toItems(meal.items));
    return result.toEntity();
  }

  @override
  Future<Meal> updateMeal(Meal meal) async {
    final result =
        await _storage.updateMeal(_toModel(meal), _toItems(meal.items));
    return result.toEntity();
  }

  @override
  Future<void> deleteMeal(String mealId) =>
      _storage.deleteMeal(_userId(), mealId);

  @override
  Future<Meal?> getMeal(String mealId) async {
    try {
      final result = await _storage.getMeal(_userId(), mealId);
      return result.toEntity();
    } catch (_) {
      return null;
    }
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
    final results = await _storage.getMeals(
      userId: userId,
      start: start,
      end: end,
      mealType: mealType,
      searchQuery: searchQuery,
      page: page,
      pageSize: pageSize,
    );
    return results.map((e) => e.toEntity()).toList();
  }

  @override
  Future<String> uploadMealImage(String userId, String filePath) async =>
      filePath;

  @override
  Future<double> getTotalCaloriesForDay(String userId, DateTime date) =>
      _storage.getTotalCaloriesForDay(userId, date);

  @override
  Future<Map<String, double>> getDailyMacros(String userId, DateTime date) =>
      _storage.getDailyMacros(userId, date);

  @override
  Future<Map<DateTime, double>> getWeeklyCalories(
    String userId,
    DateTime weekStart,
  ) {
    final end = AppDateUtils.endOfWeek(weekStart);
    return _storage.getCaloriesInRange(userId, weekStart, end);
  }

  @override
  Future<Map<DateTime, double>> getMonthlyCalories(
    String userId,
    DateTime month,
  ) {
    final start = AppDateUtils.startOfMonth(month);
    final end = AppDateUtils.endOfMonth(month);
    return _storage.getCaloriesInRange(userId, start, end);
  }

  MealModel _toModel(Meal meal) => MealModel(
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

  List<MealItemModel> _toItems(List<MealItem> items) => items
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
}
