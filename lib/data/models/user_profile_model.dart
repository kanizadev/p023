import 'package:p023/domain/entities/user_profile.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.id,
    super.name,
    super.age,
    super.gender,
    super.height,
    super.weight,
    super.goalWeight,
    super.activityLevel,
    super.calorieGoal,
    super.avatarUrl,
    super.waterGoalMl,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String,
      name: json['name'] as String?,
      age: json['age'] as int?,
      gender: json['gender'] as String?,
      height: (json['height'] as num?)?.toDouble(),
      weight: (json['weight'] as num?)?.toDouble(),
      goalWeight: (json['goal_weight'] as num?)?.toDouble(),
      activityLevel: json['activity_level'] as String?,
      calorieGoal: json['calorie_goal'] as int?,
      avatarUrl: json['avatar_url'] as String?,
      waterGoalMl: json['water_goal_ml'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age': age,
        'gender': gender,
        'height': height,
        'weight': weight,
        'goal_weight': goalWeight,
        'activity_level': activityLevel,
        'calorie_goal': calorieGoal,
        'avatar_url': avatarUrl,
        'water_goal_ml': waterGoalMl,
      };

  UserProfile toEntity() => UserProfile(
        id: id,
        name: name,
        age: age,
        gender: gender,
        height: height,
        weight: weight,
        goalWeight: goalWeight,
        activityLevel: activityLevel,
        calorieGoal: calorieGoal,
        avatarUrl: avatarUrl,
        waterGoalMl: waterGoalMl,
      );
}
