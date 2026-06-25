import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/core/constants/app_constants.dart';
import 'package:p023/domain/entities/water_log.dart';
import 'package:p023/features/dashboard/providers/dashboard_provider.dart';
import 'package:p023/features/profile/providers/profile_provider.dart';
import 'package:p023/shared/providers/providers.dart';

class WaterState {
  const WaterState({
    this.totalMl = 0,
    this.goalMl = AppConstants.defaultWaterGoalMl,
    this.logs = const [],
    this.isLoading = false,
  });

  final int totalMl;
  final int goalMl;
  final List<WaterLog> logs;
  final bool isLoading;

  int get glasses => totalMl ~/ AppConstants.glassSizeMl;
  double get progress => goalMl > 0 ? totalMl / goalMl : 0;
}

final waterProvider =
    AsyncNotifierProvider<WaterNotifier, WaterState>(WaterNotifier.new);

class WaterNotifier extends AsyncNotifier<WaterState> {
  @override
  Future<WaterState> build() async => _load();

  Future<WaterState> _load() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return const WaterState();

    final today = DateTime.now();
    final repo = ref.read(waterRepositoryProvider);
    final profile = ref.read(profileProvider).valueOrNull;

    final total = await repo.getDailyTotal(userId, today);
    final logs = await repo.getLogsForDay(userId, today);

    return WaterState(
      totalMl: total,
      goalMl: profile?.waterGoalMl ?? AppConstants.defaultWaterGoalMl,
      logs: logs,
    );
  }

  Future<void> addWater(int amountMl) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    state = const AsyncLoading();
    await ref.read(waterRepositoryProvider).addWaterLog(userId, amountMl);
    state = await AsyncValue.guard(_load);
    ref.invalidate(dashboardProvider);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }
}
