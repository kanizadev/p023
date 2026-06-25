import 'package:equatable/equatable.dart';

class WeightLog extends Equatable {
  const WeightLog({
    required this.id,
    required this.userId,
    required this.weight,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final double weight;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, userId, weight, createdAt];
}
