import 'package:p023/domain/entities/water_log.dart';

class WaterLogModel extends WaterLog {
  const WaterLogModel({
    required super.id,
    required super.userId,
    required super.amountMl,
    required super.createdAt,
  });

  factory WaterLogModel.fromJson(Map<String, dynamic> json) {
    return WaterLogModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      amountMl: json['amount_ml'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'amount_ml': amountMl,
      };

  WaterLog toEntity() => WaterLog(
        id: id,
        userId: userId,
        amountMl: amountMl,
        createdAt: createdAt,
      );
}
