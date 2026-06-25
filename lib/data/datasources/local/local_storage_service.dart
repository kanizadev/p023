import 'dart:convert';

import 'package:p023/core/constants/app_constants.dart';
import 'package:p023/core/utils/date_utils.dart';
import 'package:p023/data/models/meal_item_model.dart';
import 'package:p023/data/models/meal_model.dart';
import 'package:p023/data/models/user_profile_model.dart';
import 'package:p023/data/models/water_log_model.dart';
import 'package:p023/data/models/weight_log_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  String _mealsKey(String userId) => 'local_meals_$userId';
  String _profileKey(String userId) => 'local_profile_$userId';
  String _waterKey(String userId) => 'local_water_$userId';
  String _weightKey(String userId) => 'local_weight_$userId';

  // ── Profile ──

  Future<UserProfileModel?> getProfile(String userId) async {
    final data = _prefs.getString(_profileKey(userId));
    if (data == null) {
      return UserProfileModel(
        id: userId,
        name: 'Guest',
        calorieGoal: AppConstants.defaultCalorieGoal,
        waterGoalMl: AppConstants.defaultWaterGoalMl,
      );
    }
    return UserProfileModel.fromJson(jsonDecode(data) as Map<String, dynamic>);
  }

  Future<UserProfileModel> saveProfile(UserProfileModel profile) async {
    await _prefs.setString(_profileKey(profile.id), jsonEncode(profile.toJson()));
    return profile;
  }

  // ── Meals ──

  List<Map<String, dynamic>> _getAllMealsRaw(String userId) {
    final data = _prefs.getString(_mealsKey(userId));
    if (data == null) return [];
    return (jsonDecode(data) as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<void> _saveAllMealsRaw(
    String userId,
    List<Map<String, dynamic>> meals,
  ) async {
    await _prefs.setString(_mealsKey(userId), jsonEncode(meals));
  }

  Future<MealModel> createMeal(MealModel meal, List<MealItemModel> items) async {
    final id = meal.id.isEmpty ? const Uuid().v4() : meal.id;
    final itemsWithIds = items
        .map((i) => MealItemModel(
              id: i.id ?? const Uuid().v4(),
              foodName: i.foodName,
              grams: i.grams,
              calories: i.calories,
              protein: i.protein,
              carbs: i.carbs,
              fat: i.fat,
            ))
        .toList();

    final entry = {
      ...meal.toJson(),
      'id': id,
      'meal_items': itemsWithIds.map((e) => e.toJson()).toList(),
    };

    final all = _getAllMealsRaw(meal.userId);
    all.insert(0, entry);
    await _saveAllMealsRaw(meal.userId, all);
    return MealModel.fromJson(entry);
  }

  Future<MealModel> updateMeal(MealModel meal, List<MealItemModel> items) async {
    final all = _getAllMealsRaw(meal.userId);
    final index = all.indexWhere((m) => m['id'] == meal.id);
    if (index == -1) throw Exception('Meal not found');

    all[index] = {
      ...meal.toJson(),
      'meal_items': items.map((e) => e.toJson()).toList(),
    };
    await _saveAllMealsRaw(meal.userId, all);
    return MealModel.fromJson(all[index]);
  }

  Future<void> deleteMeal(String userId, String mealId) async {
    final all = _getAllMealsRaw(userId);
    all.removeWhere((m) => m['id'] == mealId);
    await _saveAllMealsRaw(userId, all);
  }

  Future<MealModel> getMeal(String userId, String mealId) async {
    final all = _getAllMealsRaw(userId);
    final meal = all.firstWhere((m) => m['id'] == mealId);
    return MealModel.fromJson(meal);
  }

  Future<List<MealModel>> getMeals({
    required String userId,
    DateTime? start,
    DateTime? end,
    String? mealType,
    String? searchQuery,
    int page = 0,
    int pageSize = AppConstants.mealsPageSize,
  }) async {
    var meals = _getAllMealsRaw(userId)
        .map((e) => MealModel.fromJson(e))
        .toList();

    if (start != null) {
      meals = meals
          .where((m) => !m.createdAt.isBefore(start))
          .toList();
    }
    if (end != null) {
      meals = meals.where((m) => !m.createdAt.isAfter(end)).toList();
    }
    if (mealType != null && mealType.isNotEmpty) {
      meals = meals.where((m) => m.mealType == mealType).toList();
    }
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final lower = searchQuery.toLowerCase();
      meals = meals
          .where((m) =>
              m.items.any((i) => i.foodName.toLowerCase().contains(lower)))
          .toList();
    }

    meals.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final startIndex = page * pageSize;
    if (startIndex >= meals.length) return [];
    return meals.skip(startIndex).take(pageSize).toList();
  }

  Future<double> getTotalCaloriesForDay(String userId, DateTime date) async {
    final start = AppDateUtils.startOfDay(date);
    final end = AppDateUtils.endOfDay(date);
    final meals = await getMeals(userId: userId, start: start, end: end);
    return meals.fold<double>(0, (s, m) => s + m.totalCalories);
  }

  Future<Map<String, double>> getDailyMacros(String userId, DateTime date) async {
    final start = AppDateUtils.startOfDay(date);
    final end = AppDateUtils.endOfDay(date);
    final meals = await getMeals(userId: userId, start: start, end: end);

    double protein = 0, carbs = 0, fat = 0;
    for (final meal in meals) {
      protein += meal.totalProtein;
      carbs += meal.totalCarbs;
      fat += meal.totalFat;
    }
    return {'protein': protein, 'carbs': carbs, 'fat': fat};
  }

  Future<Map<DateTime, double>> getCaloriesInRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    final meals = await getMeals(userId: userId, start: start, end: end);
    final map = <DateTime, double>{};
    for (final meal in meals) {
      final day = AppDateUtils.startOfDay(meal.createdAt);
      map[day] = (map[day] ?? 0) + meal.totalCalories;
    }
    return map;
  }

  // ── Water ──

  List<Map<String, dynamic>> _getAllWaterRaw(String userId) {
    final data = _prefs.getString(_waterKey(userId));
    if (data == null) return [];
    return (jsonDecode(data) as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<WaterLogModel> addWaterLog(String userId, int amountMl) async {
    final entry = {
      'id': const Uuid().v4(),
      'user_id': userId,
      'amount_ml': amountMl,
      'created_at': DateTime.now().toIso8601String(),
    };
    final all = _getAllWaterRaw(userId);
    all.insert(0, entry);
    await _prefs.setString(_waterKey(userId), jsonEncode(all));
    return WaterLogModel.fromJson(entry);
  }

  Future<void> deleteWaterLog(String userId, String logId) async {
    final all = _getAllWaterRaw(userId);
    all.removeWhere((w) => w['id'] == logId);
    await _prefs.setString(_waterKey(userId), jsonEncode(all));
  }

  Future<int> getDailyWaterTotal(String userId, DateTime date) async {
    final start = AppDateUtils.startOfDay(date);
    final end = AppDateUtils.endOfDay(date);
    return _getAllWaterRaw(userId)
        .where((w) {
          final created = DateTime.parse(w['created_at'] as String);
          return !created.isBefore(start) && !created.isAfter(end);
        })
        .fold<int>(0, (s, w) => s + ((w['amount_ml'] as int?) ?? 0));
  }

  Future<List<WaterLogModel>> getWaterLogsForDay(
    String userId,
    DateTime date,
  ) async {
    final start = AppDateUtils.startOfDay(date);
    final end = AppDateUtils.endOfDay(date);
    return _getAllWaterRaw(userId)
        .where((w) {
          final created = DateTime.parse(w['created_at'] as String);
          return !created.isBefore(start) && !created.isAfter(end);
        })
        .map((w) => WaterLogModel.fromJson(w))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // ── Weight ──

  Future<WeightLogModel> addWeightLog(String userId, double weight) async {
    final entry = {
      'id': const Uuid().v4(),
      'user_id': userId,
      'weight': weight,
      'created_at': DateTime.now().toIso8601String(),
    };
    final all = _getAllWeightRaw(userId);
    all.insert(0, entry);
    await _prefs.setString(_weightKey(userId), jsonEncode(all));
    return WeightLogModel.fromJson(entry);
  }

  List<Map<String, dynamic>> _getAllWeightRaw(String userId) {
    final data = _prefs.getString(_weightKey(userId));
    if (data == null) return [];
    return (jsonDecode(data) as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<List<WeightLogModel>> getWeightLogs(
    String userId, {
    int limit = 30,
  }) async {
    return _getAllWeightRaw(userId)
        .take(limit)
        .map((w) => WeightLogModel.fromJson(w))
        .toList();
  }
}
