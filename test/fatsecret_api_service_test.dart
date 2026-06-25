import 'package:flutter_test/flutter_test.dart';
import 'package:p023/data/datasources/remote/fatsecret_api_service.dart';

void main() {
  late FatSecretApiService service;

  setUp(() {
    service = FatSecretApiService();
  });

  group('FatSecretApiService parsing', () {
    test('parseSearchResults returns foods from API JSON', () {
      final results = service.parseSearchResultsForTest({
        'foods': {
          'food': [
            {
              'food_id': '3364',
              'food_name': 'Chicken Breast',
              'food_description': 'Cooked, skinless',
            },
            {
              'food_id': '35718',
              'food_name': 'Apple',
              'food_description': 'Medium, raw',
            },
          ],
        },
      });

      expect(results, hasLength(2));
      expect(results.first.foodId, '3364');
      expect(results.first.name, 'Chicken Breast');
      expect(results.last.name, 'Apple');
    });

    test('parseFoodDetail returns servings with nutrition', () {
      final food = service.parseFoodDetailForTest({
        'food': {
          'food_id': '3364',
          'food_name': 'Chicken Breast',
          'servings': {
            'serving': {
              'serving_id': '50321',
              'serving_description': '100 g',
              'metric_serving_amount': '100.000',
              'calories': '195',
              'protein': '29.55',
              'carbohydrate': '0',
              'fat': '7.72',
              'is_default': '1',
            },
          },
        },
      });

      expect(food, isNotNull);
      expect(food!.name, 'Chicken Breast');
      expect(food.servings, hasLength(1));
      expect(food.defaultServing?.calories, 195);
      expect(food.defaultServing?.protein, 29.55);
    });
  });
}
