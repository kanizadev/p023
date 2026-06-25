import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    this.name,
    this.age,
    this.gender,
    this.height,
    this.weight,
    this.goalWeight,
    this.activityLevel,
    this.calorieGoal,
    this.avatarUrl,
    this.waterGoalMl,
  });

  final String id;
  final String? name;
  final int? age;
  final String? gender;
  final double? height;
  final double? weight;
  final double? goalWeight;
  final String? activityLevel;
  final int? calorieGoal;
  final String? avatarUrl;
  final int? waterGoalMl;

  bool get isComplete =>
      name != null &&
      age != null &&
      gender != null &&
      height != null &&
      weight != null;

  UserProfile copyWith({
    String? id,
    String? name,
    int? age,
    String? gender,
    double? height,
    double? weight,
    double? goalWeight,
    String? activityLevel,
    int? calorieGoal,
    String? avatarUrl,
    int? waterGoalMl,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      goalWeight: goalWeight ?? this.goalWeight,
      activityLevel: activityLevel ?? this.activityLevel,
      calorieGoal: calorieGoal ?? this.calorieGoal,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      waterGoalMl: waterGoalMl ?? this.waterGoalMl,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        age,
        gender,
        height,
        weight,
        goalWeight,
        activityLevel,
        calorieGoal,
        avatarUrl,
        waterGoalMl,
      ];
}
