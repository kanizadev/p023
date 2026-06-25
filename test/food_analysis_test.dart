import 'package:flutter_test/flutter_test.dart';
import 'package:p023/domain/entities/food_analysis.dart';
import 'package:p023/domain/entities/meal_item.dart';

void main() {
  group('FoodAnalysis', () {
    test('fromJson parses valid AI response', () {
      final json = {
        'foods': [
          {
            'name': 'Chicken Breast',
            'portion_grams': 150,
            'calories': 248,
            'protein': 46,
            'carbs': 0,
            'fat': 5,
          },
        ],
        'total_calories': 248,
        'total_protein': 46,
        'total_carbs': 0,
        'total_fat': 5,
      };

      final analysis = FoodAnalysis.fromJson(json);

      expect(analysis.foods.length, 1);
      expect(analysis.foods.first.foodName, 'Chicken Breast');
      expect(analysis.foods.first.grams, 150);
      expect(analysis.totalCalories, 248);
      expect(analysis.totalProtein, 46);
    });

    test('fromJson calculates totals when missing', () {
      final json = {
        'foods': [
          {
            'name': 'Apple',
            'portion_grams': 100,
            'calories': 52,
            'protein': 0.3,
            'carbs': 14,
            'fat': 0.2,
          },
        ],
      };

      final analysis = FoodAnalysis.fromJson(json);

      expect(analysis.totalCalories, 52);
      expect(analysis.totalProtein, 0.3);
      expect(analysis.totalCarbs, 14);
      expect(analysis.totalFat, 0.2);
    });
  });

  group('MealItem', () {
    test('copyWith updates fields correctly', () {
      const item = MealItem(
        foodName: 'Rice',
        grams: 200,
        calories: 260,
        protein: 5,
        carbs: 58,
        fat: 0.5,
      );

      final updated = item.copyWith(calories: 300);

      expect(updated.foodName, 'Rice');
      expect(updated.calories, 300);
      expect(updated.grams, 200);
    });
  });
}
