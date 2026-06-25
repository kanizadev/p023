import 'package:p023/domain/entities/weight_log.dart';

class WeightLogModel extends WeightLog {
  const WeightLogModel({
    required super.id,
    required super.userId,
    required super.weight,
    required super.createdAt,
  });

  factory WeightLogModel.fromJson(Map<String, dynamic> json) {
    return WeightLogModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      weight: (json['weight'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'weight': weight,
      };

  WeightLog toEntity() => WeightLog(
        id: id,
        userId: userId,
        weight: weight,
        createdAt: createdAt,
      );
}
