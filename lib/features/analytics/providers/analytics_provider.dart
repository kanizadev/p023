import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/core/utils/date_utils.dart';
import 'package:p023/domain/entities/weight_log.dart';
import 'package:p023/shared/providers/providers.dart';

class AnalyticsData {
  const AnalyticsData({
    required this.dailyCalories,
    required this.weeklyCalories,
    required this.monthlyCalories,
    required this.dailyMacros,
    required this.weightLogs,
    required this.calorieGoal,
    required this.currentWeight,
    required this.goalWeight,
  });

  final double dailyCalories;
  final Map<DateTime, double> weeklyCalories;
  final Map<DateTime, double> monthlyCalories;
  final Map<String, double> dailyMacros;
  final List<WeightLog> weightLogs;
  final int calorieGoal;
  final double? currentWeight;
  final double? goalWeight;
}

final analyticsProvider =
    AsyncNotifierProvider<AnalyticsNotifier, AnalyticsData>(
  AnalyticsNotifier.new,
);

class AnalyticsNotifier extends AsyncNotifier<AnalyticsData> {
  @override
  Future<AnalyticsData> build() async => _load();

  Future<AnalyticsData> _load() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) {
      return const AnalyticsData(
        dailyCalories: 0,
        weeklyCalories: {},
        monthlyCalories: {},
        dailyMacros: {},
        weightLogs: [],
        calorieGoal: 2000,
        currentWeight: null,
        goalWeight: null,
      );
    }

    final today = DateTime.now();
    final mealRepo = ref.read(mealRepositoryProvider);
    final weightRepo = ref.read(weightRepositoryProvider);
    final profile = await ref.read(profileRepositoryProvider).getProfile(userId);

    final dailyCalories =
        await mealRepo.getTotalCaloriesForDay(userId, today);
    final weekly = await mealRepo.getWeeklyCalories(
      userId,
      AppDateUtils.startOfWeek(today),
    );
    final monthly = await mealRepo.getMonthlyCalories(userId, today);
    final macros = await mealRepo.getDailyMacros(userId, today);
    final weights = await weightRepo.getWeightLogs(userId);

    return AnalyticsData(
      dailyCalories: dailyCalories,
      weeklyCalories: weekly,
      monthlyCalories: monthly,
      dailyMacros: macros,
      weightLogs: weights,
      calorieGoal: profile?.calorieGoal ?? 2000,
      currentWeight: profile?.weight,
      goalWeight: profile?.goalWeight,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<void> addWeight(double weight) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    await ref.read(weightRepositoryProvider).addWeightLog(userId, weight);
    await refresh();
  }
}
