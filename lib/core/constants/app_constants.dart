class AppConstants {
  AppConstants._();

  static const String appName = 'CalorieAI';
  static const String mealImagesBucket = 'meal-images';
  static const String profileImagesBucket = 'profile-images';

  static const int defaultCalorieGoal = 2000;
  static const int defaultWaterGoalMl = 2500;
  static const int glassSizeMl = 250;

  static const int imageMaxWidth = 1024;
  static const int imageQuality = 75;

  static const int mealsPageSize = 20;

  static const List<String> mealTypes = [
    'breakfast',
    'lunch',
    'dinner',
    'snacks',
  ];

  static const List<String> activityLevels = [
    'sedentary',
    'light',
    'moderate',
    'active',
    'very_active',
  ];

  static const List<String> genders = ['male', 'female', 'other'];
}
