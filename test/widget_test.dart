import 'package:flutter_test/flutter_test.dart';
import 'package:p023/domain/entities/food_analysis.dart';

void main() {
  testWidgets('CalorieAI app smoke test placeholder', (tester) async {
    expect(FoodAnalysis.fromJson({
      'foods': [],
      'total_calories': 0,
      'total_protein': 0,
      'total_carbs': 0,
      'total_fat': 0,
    }).foods, isEmpty);
  });
}
