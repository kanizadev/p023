import 'package:p023/data/models/weight_log_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseWeightDatasource {
  SupabaseWeightDatasource(this._client);

  final SupabaseClient _client;

  Future<WeightLogModel> addWeightLog(String userId, double weight) async {
    final response = await _client
        .from('weight_logs')
        .insert({'user_id': userId, 'weight': weight})
        .select()
        .single();
    return WeightLogModel.fromJson(response);
  }

  Future<List<WeightLogModel>> getWeightLogs(
    String userId, {
    int limit = 30,
  }) async {
    final response = await _client
        .from('weight_logs')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List<dynamic>)
        .map((e) => WeightLogModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
