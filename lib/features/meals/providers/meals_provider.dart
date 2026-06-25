import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/core/constants/app_constants.dart';
import 'package:p023/core/utils/date_utils.dart';
import 'package:p023/domain/entities/meal.dart';
import 'package:p023/features/dashboard/providers/dashboard_provider.dart';
import 'package:p023/shared/providers/providers.dart';

enum HistoryPeriod { daily, weekly, monthly }

class MealsState {
  const MealsState({
    this.meals = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.page = 0,
    this.searchQuery = '',
    this.mealTypeFilter,
    this.period = HistoryPeriod.daily,
  });

  final List<Meal> meals;
  final bool isLoading;
  final bool hasMore;
  final int page;
  final String searchQuery;
  final String? mealTypeFilter;
  final HistoryPeriod period;

  MealsState copyWith({
    List<Meal>? meals,
    bool? isLoading,
    bool? hasMore,
    int? page,
    String? searchQuery,
    String? mealTypeFilter,
    HistoryPeriod? period,
  }) {
    return MealsState(
      meals: meals ?? this.meals,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      searchQuery: searchQuery ?? this.searchQuery,
      mealTypeFilter: mealTypeFilter ?? this.mealTypeFilter,
      period: period ?? this.period,
    );
  }
}

final mealsProvider =
    NotifierProvider<MealsNotifier, MealsState>(MealsNotifier.new);

class MealsNotifier extends Notifier<MealsState> {
  @override
  MealsState build() {
    Future.microtask(loadMeals);
    return const MealsState();
  }

  (DateTime, DateTime) _dateRange() {
    final now = DateTime.now();
    switch (state.period) {
      case HistoryPeriod.daily:
        return (AppDateUtils.startOfDay(now), AppDateUtils.endOfDay(now));
      case HistoryPeriod.weekly:
        return (
          AppDateUtils.startOfWeek(now),
          AppDateUtils.endOfWeek(now),
        );
      case HistoryPeriod.monthly:
        return (
          AppDateUtils.startOfMonth(now),
          AppDateUtils.endOfMonth(now),
        );
    }
  }

  Future<void> loadMeals({bool refresh = false}) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);

    final page = refresh ? 0 : state.page;
    final (start, end) = _dateRange();

    try {
      final meals = await ref.read(mealRepositoryProvider).getMeals(
            userId: userId,
            start: start,
            end: end,
            mealType: state.mealTypeFilter,
            searchQuery: state.searchQuery.isEmpty ? null : state.searchQuery,
            page: page,
            pageSize: AppConstants.mealsPageSize,
          );

      state = state.copyWith(
        meals: refresh ? meals : [...state.meals, ...meals],
        isLoading: false,
        hasMore: meals.length >= AppConstants.mealsPageSize,
        page: page + 1,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void setPeriod(HistoryPeriod period) {
    state = state.copyWith(period: period, page: 0, meals: []);
    loadMeals(refresh: true);
  }

  void setSearch(String query) {
    state = state.copyWith(searchQuery: query, page: 0, meals: []);
    loadMeals(refresh: true);
  }

  void setMealTypeFilter(String? type) {
    state = state.copyWith(mealTypeFilter: type, page: 0, meals: []);
    loadMeals(refresh: true);
  }

  Future<void> deleteMeal(String mealId) async {
    await ref.read(mealRepositoryProvider).deleteMeal(mealId);
    state = state.copyWith(
      meals: state.meals.where((m) => m.id != mealId).toList(),
    );
    ref.invalidate(dashboardProvider);
  }
}
