import 'package:p023/domain/entities/meal.dart';

abstract class MealRepository {
  Future<Meal> createMeal(Meal meal);
  Future<Meal> updateMeal(Meal meal);
  Future<void> deleteMeal(String mealId);
  Future<Meal?> getMeal(String mealId);
  Future<List<Meal>> getMeals({
    required String userId,
    DateTime? start,
    DateTime? end,
    String? mealType,
    String? searchQuery,
    int page = 0,
    int pageSize = 20,
  });
  Future<String> uploadMealImage(String userId, String filePath);
  Future<double> getTotalCaloriesForDay(String userId, DateTime date);
  Future<Map<String, double>> getDailyMacros(String userId, DateTime date);
  Future<Map<DateTime, double>> getWeeklyCalories(String userId, DateTime weekStart);
  Future<Map<DateTime, double>> getMonthlyCalories(String userId, DateTime month);
}
