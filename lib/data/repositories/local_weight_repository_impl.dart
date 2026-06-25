import 'package:p023/data/datasources/local/local_storage_service.dart';
import 'package:p023/domain/entities/weight_log.dart';
import 'package:p023/domain/repositories/weight_repository.dart';

class LocalWeightRepositoryImpl implements WeightRepository {
  LocalWeightRepositoryImpl(this._storage);

  final LocalStorageService _storage;

  @override
  Future<WeightLog> addWeightLog(String userId, double weight) async {
    final result = await _storage.addWeightLog(userId, weight);
    return result.toEntity();
  }

  @override
  Future<List<WeightLog>> getWeightLogs(String userId, {int limit = 30}) async {
    final logs = await _storage.getWeightLogs(userId, limit: limit);
    return logs.map((e) => e.toEntity()).toList();
  }
}
