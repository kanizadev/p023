import 'package:equatable/equatable.dart';

class MealItem extends Equatable {
  const MealItem({
    this.id,
    required this.foodName,
    required this.grams,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  final String? id;
  final String foodName;
  final double grams;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  MealItem copyWith({
    String? id,
    String? foodName,
    double? grams,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
  }) {
    return MealItem(
      id: id ?? this.id,
      foodName: foodName ?? this.foodName,
      grams: grams ?? this.grams,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
    );
  }

  @override
  List<Object?> get props =>
      [id, foodName, grams, calories, protein, carbs, fat];
}
