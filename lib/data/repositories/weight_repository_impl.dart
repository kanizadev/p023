import 'package:p023/data/datasources/remote/supabase_weight_datasource.dart';
import 'package:p023/domain/entities/weight_log.dart';
import 'package:p023/domain/repositories/weight_repository.dart';

class WeightRepositoryImpl implements WeightRepository {
  WeightRepositoryImpl(this._datasource);

  final SupabaseWeightDatasource _datasource;

  @override
  Future<WeightLog> addWeightLog(String userId, double weight) async {
    final result = await _datasource.addWeightLog(userId, weight);
    return result.toEntity();
  }

  @override
  Future<List<WeightLog>> getWeightLogs(String userId, {int limit = 30}) async {
    final results = await _datasource.getWeightLogs(userId, limit: limit);
    return results.map((e) => e.toEntity()).toList();
  }
}
