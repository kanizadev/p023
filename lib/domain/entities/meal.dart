import 'package:equatable/equatable.dart';
import 'package:p023/domain/entities/meal_item.dart';

class Meal extends Equatable {
  const Meal({
    required this.id,
    required this.userId,
    this.imageUrl,
    required this.mealType,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.createdAt,
    this.items = const [],
  });

  final String id;
  final String userId;
  final String? imageUrl;
  final String mealType;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final DateTime createdAt;
  final List<MealItem> items;

  Meal copyWith({
    String? id,
    String? userId,
    String? imageUrl,
    String? mealType,
    double? totalCalories,
    double? totalProtein,
    double? totalCarbs,
    double? totalFat,
    DateTime? createdAt,
    List<MealItem>? items,
  }) {
    return Meal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      imageUrl: imageUrl ?? this.imageUrl,
      mealType: mealType ?? this.mealType,
      totalCalories: totalCalories ?? this.totalCalories,
      totalProtein: totalProtein ?? this.totalProtein,
      totalCarbs: totalCarbs ?? this.totalCarbs,
      totalFat: totalFat ?? this.totalFat,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        imageUrl,
        mealType,
        totalCalories,
        totalProtein,
        totalCarbs,
        totalFat,
        createdAt,
        items,
      ];
}
