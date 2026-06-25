import 'package:p023/data/datasources/remote/fatsecret_api_service.dart';
import 'package:p023/domain/entities/fatsecret_food.dart';
import 'package:p023/domain/repositories/fatsecret_repository.dart';

class FatSecretRepositoryImpl implements FatSecretRepository {
  FatSecretRepositoryImpl(this._service);

  final FatSecretApiService _service;

  @override
  Future<FatSecretFood> getFood(String foodId) => _service.getFood(foodId);

  @override
  Future<List<FatSecretFood>> searchFoods(String query) =>
      _service.searchFoods(query);
}
