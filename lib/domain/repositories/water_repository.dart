import 'package:p023/domain/entities/water_log.dart';

abstract class WaterRepository {
  Future<WaterLog> addWaterLog(String userId, int amountMl);
  Future<void> deleteWaterLog(String logId);
  Future<int> getDailyTotal(String userId, DateTime date);
  Future<List<WaterLog>> getLogsForDay(String userId, DateTime date);
}
