import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/core/constants/app_constants.dart';
import 'package:p023/core/utils/date_utils.dart';
import 'package:p023/domain/entities/meal.dart';
import 'package:p023/shared/providers/providers.dart';

class DashboardData {
  const DashboardData({
    required this.caloriesConsumed,
    required this.calorieGoal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.weeklyCalories,
    required this.waterTotal,
    required this.waterGoal,
  });

  final double caloriesConsumed;
  final int calorieGoal;
  final double protein;
  final double carbs;
  final double fat;
  final Map<DateTime, double> weeklyCalories;
  final int waterTotal;
  final int waterGoal;

  double get caloriesRemaining =>
      (calorieGoal - caloriesConsumed).clamp(0, calorieGoal.toDouble());

  double get calorieProgress =>
      calorieGoal > 0 ? caloriesConsumed / calorieGoal : 0;
}

final dashboardProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardData>(
  DashboardNotifier.new,
);

class DashboardNotifier extends AsyncNotifier<DashboardData> {
  @override
  Future<DashboardData> build() async => _load();

  Future<DashboardData> _load() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) {
      return const DashboardData(
        caloriesConsumed: 0,
        calorieGoal: AppConstants.defaultCalorieGoal,
        protein: 0,
        carbs: 0,
        fat: 0,
        weeklyCalories: {},
        waterTotal: 0,
        waterGoal: AppConstants.defaultWaterGoalMl,
      );
    }

    final today = DateTime.now();
    final mealRepo = ref.read(mealRepositoryProvider);
    final waterRepo = ref.read(waterRepositoryProvider);
    final profile = await ref.read(profileRepositoryProvider).getProfile(userId);

    final calories = await mealRepo.getTotalCaloriesForDay(userId, today);
    final macros = await mealRepo.getDailyMacros(userId, today);
    final weekly = await mealRepo.getWeeklyCalories(
      userId,
      AppDateUtils.startOfWeek(today),
    );
    final water = await waterRepo.getDailyTotal(userId, today);

    return DashboardData(
      caloriesConsumed: calories,
      calorieGoal: profile?.calorieGoal ?? AppConstants.defaultCalorieGoal,
      protein: macros['protein'] ?? 0,
      carbs: macros['carbs'] ?? 0,
      fat: macros['fat'] ?? 0,
      weeklyCalories: weekly,
      waterTotal: water,
      waterGoal: profile?.waterGoalMl ?? AppConstants.defaultWaterGoalMl,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }
}

final todayMealsProvider = FutureProvider<List<Meal>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  final today = DateTime.now();
  return ref.read(mealRepositoryProvider).getMeals(
        userId: userId,
        start: AppDateUtils.startOfDay(today),
        end: AppDateUtils.endOfDay(today),
      );
});
