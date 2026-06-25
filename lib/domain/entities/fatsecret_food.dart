import 'package:equatable/equatable.dart';

class FatSecretServing extends Equatable {
  const FatSecretServing({
    required this.servingId,
    required this.description,
    required this.grams,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.isDefault = false,
  });

  final String servingId;
  final String description;
  final double grams;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final bool isDefault;

  @override
  List<Object?> get props =>
      [servingId, description, grams, calories, protein, carbs, fat, isDefault];
}

class FatSecretFood extends Equatable {
  const FatSecretFood({
    required this.foodId,
    required this.name,
    this.brandName,
    this.description,
    this.servings = const [],
  });

  final String foodId;
  final String name;
  final String? brandName;
  final String? description;
  final List<FatSecretServing> servings;

  String get displayName =>
      brandName != null && brandName!.isNotEmpty ? '$name ($brandName)' : name;

  FatSecretServing? get defaultServing {
    if (servings.isEmpty) return null;
    return servings.firstWhere(
      (s) => s.isDefault,
      orElse: () => servings.first,
    );
  }

  @override
  List<Object?> get props => [foodId, name, brandName, description, servings];
}
