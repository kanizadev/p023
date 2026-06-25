import 'package:p023/domain/entities/weight_log.dart';

abstract class WeightRepository {
  Future<WeightLog> addWeightLog(String userId, double weight);
  Future<List<WeightLog>> getWeightLogs(String userId, {int limit = 30});
}
