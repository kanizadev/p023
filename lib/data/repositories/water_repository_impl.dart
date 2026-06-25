import 'package:p023/data/datasources/remote/supabase_water_datasource.dart';
import 'package:p023/domain/entities/water_log.dart';
import 'package:p023/domain/repositories/water_repository.dart';

class WaterRepositoryImpl implements WaterRepository {
  WaterRepositoryImpl(this._datasource);

  final SupabaseWaterDatasource _datasource;

  @override
  Future<WaterLog> addWaterLog(String userId, int amountMl) async {
    final result = await _datasource.addWaterLog(userId, amountMl);
    return result.toEntity();
  }

  @override
  Future<void> deleteWaterLog(String logId) =>
      _datasource.deleteWaterLog(logId);

  @override
  Future<int> getDailyTotal(String userId, DateTime date) =>
      _datasource.getDailyTotal(userId, date);

  @override
  Future<List<WaterLog>> getLogsForDay(String userId, DateTime date) async {
    final results = await _datasource.getLogsForDay(userId, date);
    return results.map((e) => e.toEntity()).toList();
  }
}
