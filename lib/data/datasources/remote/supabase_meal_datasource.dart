import 'dart:io';

import 'package:p023/core/constants/app_constants.dart';
import 'package:p023/core/utils/date_utils.dart';
import 'package:p023/data/models/meal_item_model.dart';
import 'package:p023/data/models/meal_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseMealDatasource {
  SupabaseMealDatasource(this._client);

  final SupabaseClient _client;

  Future<MealModel> createMeal(MealModel meal, List<MealItemModel> items) async {
    final mealResponse = await _client
        .from('meals')
        .insert(meal.toJson()..remove('id'))
        .select()
        .single();

    final mealId = mealResponse['id'] as String;
    if (items.isNotEmpty) {
      final itemsData = items
          .map((item) => {...item.toJson(), 'meal_id': mealId})
          .toList();
      await _client.from('meal_items').insert(itemsData);
    }

    return getMeal(mealId);
  }

  Future<MealModel> updateMeal(MealModel meal, List<MealItemModel> items) async {
    await _client.from('meals').update({
      'meal_type': meal.mealType,
      'total_calories': meal.totalCalories,
      'total_protein': meal.totalProtein,
      'total_carbs': meal.totalCarbs,
      'total_fat': meal.totalFat,
      'image_url': meal.imageUrl,
    }).eq('id', meal.id);

    await _client.from('meal_items').delete().eq('meal_id', meal.id);
    if (items.isNotEmpty) {
      final itemsData = items
          .map((item) => {...item.toJson(), 'meal_id': meal.id})
          .toList();
      await _client.from('meal_items').insert(itemsData);
    }

    return getMeal(meal.id);
  }

  Future<void> deleteMeal(String mealId) async {
    await _client.from('meal_items').delete().eq('meal_id', mealId);
    await _client.from('meals').delete().eq('id', mealId);
  }

  Future<MealModel> getMeal(String mealId) async {
    final response = await _client
        .from('meals')
        .select('*, meal_items(*)')
        .eq('id', mealId)
        .single();
    return MealModel.fromJson(response);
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
    var query = _client
        .from('meals')
        .select('*, meal_items(*)')
        .eq('user_id', userId);

    if (start != null) {
      query = query.gte('created_at', start.toIso8601String());
    }
    if (end != null) {
      query = query.lte('created_at', end.toIso8601String());
    }
    if (mealType != null && mealType.isNotEmpty) {
      query = query.eq('meal_type', mealType);
    }

    final response = await query
        .order('created_at', ascending: false)
        .range(page * pageSize, (page + 1) * pageSize - 1);

    var meals = (response as List<dynamic>)
        .map((e) => MealModel.fromJson(e as Map<String, dynamic>))
        .toList();

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final lower = searchQuery.toLowerCase();
      meals = meals.where((meal) {
        return meal.items.any(
          (item) => item.foodName.toLowerCase().contains(lower),
        );
      }).toList();
    }

    return meals;
  }

  Future<String> uploadMealImage(String userId, String filePath) async {
    final fileName =
        '$userId/meal_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _client.storage
        .from(AppConstants.mealImagesBucket)
        .upload(fileName, File(filePath));
    return _client.storage
        .from(AppConstants.mealImagesBucket)
        .getPublicUrl(fileName);
  }

  Future<double> getTotalCaloriesForDay(String userId, DateTime date) async {
    final start = AppDateUtils.startOfDay(date);
    final end = AppDateUtils.endOfDay(date);
    final response = await _client
        .from('meals')
        .select('total_calories')
        .eq('user_id', userId)
        .gte('created_at', start.toIso8601String())
        .lte('created_at', end.toIso8601String());

    return (response as List<dynamic>).fold<double>(
      0,
      (sum, item) => sum + ((item['total_calories'] as num?)?.toDouble() ?? 0),
    );
  }

  Future<Map<String, double>> getDailyMacros(String userId, DateTime date) async {
    final start = AppDateUtils.startOfDay(date);
    final end = AppDateUtils.endOfDay(date);
    final response = await _client
        .from('meals')
        .select('total_protein, total_carbs, total_fat')
        .eq('user_id', userId)
        .gte('created_at', start.toIso8601String())
        .lte('created_at', end.toIso8601String());

    double protein = 0, carbs = 0, fat = 0;
    for (final item in response as List<dynamic>) {
      protein += (item['total_protein'] as num?)?.toDouble() ?? 0;
      carbs += (item['total_carbs'] as num?)?.toDouble() ?? 0;
      fat += (item['total_fat'] as num?)?.toDouble() ?? 0;
    }
    return {'protein': protein, 'carbs': carbs, 'fat': fat};
  }

  Future<Map<DateTime, double>> getCaloriesInRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    final response = await _client
        .from('meals')
        .select('total_calories, created_at')
        .eq('user_id', userId)
        .gte('created_at', start.toIso8601String())
        .lte('created_at', end.toIso8601String());

    final map = <DateTime, double>{};
    for (final item in response as List<dynamic>) {
      final date = DateTime.parse(item['created_at'] as String);
      final day = AppDateUtils.startOfDay(date);
      map[day] = (map[day] ?? 0) +
          ((item['total_calories'] as num?)?.toDouble() ?? 0);
    }
    return map;
  }
}
