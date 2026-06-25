import 'package:equatable/equatable.dart';

class WaterLog extends Equatable {
  const WaterLog({
    required this.id,
    required this.userId,
    required this.amountMl,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final int amountMl;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, userId, amountMl, createdAt];
}
