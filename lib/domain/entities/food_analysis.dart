import 'package:equatable/equatable.dart';
import 'package:p023/domain/entities/meal_item.dart';

class FoodAnalysis extends Equatable {
  const FoodAnalysis({
    required this.foods,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
  });

  final List<MealItem> foods;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;

  FoodAnalysis copyWith({
    List<MealItem>? foods,
    double? totalCalories,
    double? totalProtein,
    double? totalCarbs,
    double? totalFat,
  }) {
    return FoodAnalysis(
      foods: foods ?? this.foods,
      totalCalories: totalCalories ?? this.totalCalories,
      totalProtein: totalProtein ?? this.totalProtein,
      totalCarbs: totalCarbs ?? this.totalCarbs,
      totalFat: totalFat ?? this.totalFat,
    );
  }

  static FoodAnalysis fromJson(Map<String, dynamic> json) {
    final foodsJson = json['foods'] as List<dynamic>? ?? [];
    final foods = foodsJson.map((item) {
      final map = item as Map<String, dynamic>;
      return MealItem(
        foodName: map['name'] as String? ?? 'Unknown',
        grams: (map['portion_grams'] as num?)?.toDouble() ?? 0,
        calories: (map['calories'] as num?)?.toDouble() ?? 0,
        protein: (map['protein'] as num?)?.toDouble() ?? 0,
        carbs: (map['carbs'] as num?)?.toDouble() ?? 0,
        fat: (map['fat'] as num?)?.toDouble() ?? 0,
      );
    }).toList();

    return FoodAnalysis(
      foods: foods,
      totalCalories: (json['total_calories'] as num?)?.toDouble() ??
          foods.fold(0.0, (sum, f) => sum + f.calories),
      totalProtein: (json['total_protein'] as num?)?.toDouble() ??
          foods.fold(0.0, (sum, f) => sum + f.protein),
      totalCarbs: (json['total_carbs'] as num?)?.toDouble() ??
          foods.fold(0.0, (sum, f) => sum + f.carbs),
      totalFat: (json['total_fat'] as num?)?.toDouble() ??
          foods.fold(0.0, (sum, f) => sum + f.fat),
    );
  }

  @override
  List<Object?> get props =>
      [foods, totalCalories, totalProtein, totalCarbs, totalFat];
}
