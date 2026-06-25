import 'package:p023/data/datasources/local/local_storage_service.dart';
import 'package:p023/domain/entities/water_log.dart';
import 'package:p023/domain/repositories/water_repository.dart';

class LocalWaterRepositoryImpl implements WaterRepository {
  LocalWaterRepositoryImpl(this._storage, this._userId);

  final LocalStorageService _storage;
  final String Function() _userId;

  @override
  Future<WaterLog> addWaterLog(String userId, int amountMl) async {
    final result = await _storage.addWaterLog(userId, amountMl);
    return result.toEntity();
  }

  @override
  Future<void> deleteWaterLog(String logId) async {
    await _storage.deleteWaterLog(_userId(), logId);
  }

  @override
  Future<int> getDailyTotal(String userId, DateTime date) =>
      _storage.getDailyWaterTotal(userId, date);

  @override
  Future<List<WaterLog>> getLogsForDay(String userId, DateTime date) async {
    final logs = await _storage.getWaterLogsForDay(userId, date);
    return logs.map((e) => e.toEntity()).toList();
  }
}
