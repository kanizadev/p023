import 'package:p023/core/utils/date_utils.dart';
import 'package:p023/data/models/water_log_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseWaterDatasource {
  SupabaseWaterDatasource(this._client);

  final SupabaseClient _client;

  Future<WaterLogModel> addWaterLog(String userId, int amountMl) async {
    final response = await _client
        .from('water_logs')
        .insert({'user_id': userId, 'amount_ml': amountMl})
        .select()
        .single();
    return WaterLogModel.fromJson(response);
  }

  Future<void> deleteWaterLog(String logId) async {
    await _client.from('water_logs').delete().eq('id', logId);
  }

  Future<int> getDailyTotal(String userId, DateTime date) async {
    final start = AppDateUtils.startOfDay(date);
    final end = AppDateUtils.endOfDay(date);
    final response = await _client
        .from('water_logs')
        .select('amount_ml')
        .eq('user_id', userId)
        .gte('created_at', start.toIso8601String())
        .lte('created_at', end.toIso8601String());

    return (response as List<dynamic>).fold<int>(
      0,
      (sum, item) => sum + ((item['amount_ml'] as int?) ?? 0),
    );
  }

  Future<List<WaterLogModel>> getLogsForDay(String userId, DateTime date) async {
    final start = AppDateUtils.startOfDay(date);
    final end = AppDateUtils.endOfDay(date);
    final response = await _client
        .from('water_logs')
        .select()
        .eq('user_id', userId)
        .gte('created_at', start.toIso8601String())
        .lte('created_at', end.toIso8601String())
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => WaterLogModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
