import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/core/constants/app_constants.dart';
import 'package:p023/core/theme/app_colors.dart';
import 'package:p023/core/utils/date_utils.dart';
import 'package:p023/domain/entities/meal.dart';
import 'package:p023/features/meals/providers/meals_provider.dart';
import 'package:p023/shared/widgets/empty_state_view.dart';
import 'package:p023/shared/widgets/loading_view.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(mealsProvider.notifier).loadMeals();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mealsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Meal History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search meals...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              ref.read(mealsProvider.notifier).setSearch('');
                            },
                          )
                        : null,
                  ),
                  onSubmitted: (v) =>
                      ref.read(mealsProvider.notifier).setSearch(v),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _PeriodChip(
                        label: 'Today',
                        selected: state.period == HistoryPeriod.daily,
                        onTap: () => ref
                            .read(mealsProvider.notifier)
                            .setPeriod(HistoryPeriod.daily),
                      ),
                      _PeriodChip(
                        label: 'Week',
                        selected: state.period == HistoryPeriod.weekly,
                        onTap: () => ref
                            .read(mealsProvider.notifier)
                            .setPeriod(HistoryPeriod.weekly),
                      ),
                      _PeriodChip(
                        label: 'Month',
                        selected: state.period == HistoryPeriod.monthly,
                        onTap: () => ref
                            .read(mealsProvider.notifier)
                            .setPeriod(HistoryPeriod.monthly),
                      ),
                      const SizedBox(width: 8),
                      ...AppConstants.mealTypes.map(
                        (type) => _PeriodChip(
                          label: type[0].toUpperCase() + type.substring(1),
                          selected: state.mealTypeFilter == type,
                          onTap: () => ref
                              .read(mealsProvider.notifier)
                              .setMealTypeFilter(
                                state.mealTypeFilter == type ? null : type,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(mealsProvider.notifier).loadMeals(refresh: true),
              child: state.meals.isEmpty && !state.isLoading
                  ? ListView(
                      children: const [
                        EmptyStateView(
                          icon: Icons.restaurant_outlined,
                          title: 'No meals found',
                          subtitle: 'Scan food to start logging meals',
                        ),
                      ],
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount:
                          state.meals.length + (state.isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= state.meals.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: LoadingView(),
                          );
                        }
                        return _MealCard(
                          meal: state.meals[index],
                          onDelete: () => ref
                              .read(mealsProvider.notifier)
                              .deleteMeal(state.meals[index].id),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary.withValues(alpha: 0.2),
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal, required this.onDelete});

  final Meal meal;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: meal.imageUrl != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: meal.imageUrl!,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              )
            : Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.restaurant, color: AppColors.primary),
              ),
        title: Text(
          meal.items.map((e) => e.foodName).join(', '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${meal.mealType[0].toUpperCase()}${meal.mealType.substring(1)} · '
          '${AppDateUtils.formatTime(meal.createdAt)} · '
          '${meal.totalCalories.toInt()} kcal',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Delete Meal'),
                content: const Text('Are you sure you want to delete this meal?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            );
            if (confirm == true) onDelete();
          },
        ),
      ),
    );
  }
}
