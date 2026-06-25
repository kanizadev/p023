import 'package:p023/domain/entities/fatsecret_food.dart';

abstract class FatSecretRepository {
  Future<List<FatSecretFood>> searchFoods(String query);

  Future<FatSecretFood> getFood(String foodId);
}
