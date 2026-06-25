import 'package:p023/data/models/meal_item_model.dart';
import 'package:p023/domain/entities/meal.dart';

class MealModel extends Meal {
  const MealModel({
    required super.id,
    required super.userId,
    super.imageUrl,
    required super.mealType,
    required super.totalCalories,
    required super.totalProtein,
    required super.totalCarbs,
    required super.totalFat,
    required super.createdAt,
    super.items = const [],
  });

  factory MealModel.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['meal_items'] as List<dynamic>?;
    final items = itemsJson
            ?.map((e) => MealItemModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        <MealItemModel>[];

    return MealModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      imageUrl: json['image_url'] as String?,
      mealType: json['meal_type'] as String? ?? 'snacks',
      totalCalories: (json['total_calories'] as num?)?.toDouble() ?? 0,
      totalProtein: (json['total_protein'] as num?)?.toDouble() ?? 0,
      totalCarbs: (json['total_carbs'] as num?)?.toDouble() ?? 0,
      totalFat: (json['total_fat'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      items: items,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'image_url': imageUrl,
        'meal_type': mealType,
        'total_calories': totalCalories,
        'total_protein': totalProtein,
        'total_carbs': totalCarbs,
        'total_fat': totalFat,
        'created_at': createdAt.toIso8601String(),
      };

  Meal toEntity() => Meal(
        id: id,
        userId: userId,
        imageUrl: imageUrl,
        mealType: mealType,
        totalCalories: totalCalories,
        totalProtein: totalProtein,
        totalCarbs: totalCarbs,
        totalFat: totalFat,
        createdAt: createdAt,
        items: items.map((e) => (e as MealItemModel).toEntity()).toList(),
      );
}
