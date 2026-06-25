import 'package:p023/domain/entities/meal_item.dart';

class MealItemModel extends MealItem {
  const MealItemModel({
    super.id,
    required super.foodName,
    required super.grams,
    required super.calories,
    required super.protein,
    required super.carbs,
    required super.fat,
  });

  factory MealItemModel.fromJson(Map<String, dynamic> json) {
    return MealItemModel(
      id: json['id'] as String?,
      foodName: json['food_name'] as String? ?? '',
      grams: (json['grams'] as num?)?.toDouble() ?? 0,
      calories: (json['calories'] as num?)?.toDouble() ?? 0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'food_name': foodName,
        'grams': grams,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
      };

  MealItem toEntity() => MealItem(
        id: id,
        foodName: foodName,
        grams: grams,
        calories: calories,
        protein: protein,
        carbs: carbs,
        fat: fat,
      );
}
