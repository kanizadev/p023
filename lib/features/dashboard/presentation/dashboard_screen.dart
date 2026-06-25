import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p023/core/theme/app_colors.dart';
import 'package:p023/core/utils/date_utils.dart';
import 'package:p023/core/utils/responsive.dart';
import 'package:p023/features/dashboard/providers/dashboard_provider.dart';
import 'package:p023/features/profile/providers/profile_provider.dart';
import 'package:p023/shared/widgets/error_view.dart';
import 'package:p023/shared/widgets/glass_card.dart';
import 'package:p023/shared/widgets/loading_view.dart';
import 'package:p023/shared/widgets/macro_chip.dart';
import 'package:p023/shared/widgets/progress_ring.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final profile = ref.watch(profileProvider);

    return Scaffold(
      body: SafeArea(
        child: dashboard.when(
          loading: () => const LoadingView(message: 'Loading dashboard...'),
          error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.read(dashboardProvider.notifier).refresh(),
          ),
          data: (data) => RefreshIndicator(
            onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: Responsive.pagePadding(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${profile.valueOrNull?.name ?? 'there'} 👋',
                          style:
                              Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppDateUtils.formatDate(DateTime.now()),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        ),
                        const SizedBox(height: 24),
                        _CalorieSummaryCard(data: data),
                        const SizedBox(height: 20),
                        _MacroSection(data: data),
                        const SizedBox(height: 20),
                        _WeeklyChart(data: data),
                        const SizedBox(height: 20),
                        _QuickActions(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CalorieSummaryCard extends StatelessWidget {
  const _CalorieSummaryCard({required this.data});
  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          ProgressRing(
            progress: data.calorieProgress,
            size: 120,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${data.caloriesConsumed.toInt()}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'kcal',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatRow(
                  label: 'Consumed',
                  value: '${data.caloriesConsumed.toInt()} kcal',
                ),
                const SizedBox(height: 8),
                _StatRow(
                  label: 'Remaining',
                  value: '${data.caloriesRemaining.toInt()} kcal',
                  color: AppColors.primary,
                ),
                const SizedBox(height: 8),
                _StatRow(
                  label: 'Daily Goal',
                  value: '${data.calorieGoal} kcal',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
        ),
      ],
    );
  }
}

class _MacroSection extends StatelessWidget {
  const _MacroSection({required this.data});
  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nutrition',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              MacroChip(
                label: 'Protein',
                value: '${data.protein.toInt()}',
                unit: 'g',
                color: AppColors.protein,
              ),
              const SizedBox(width: 8),
              MacroChip(
                label: 'Carbs',
                value: '${data.carbs.toInt()}',
                unit: 'g',
                color: AppColors.carbs,
              ),
              const SizedBox(width: 8),
              MacroChip(
                label: 'Fat',
                value: '${data.fat.toInt()}',
                unit: 'g',
                color: AppColors.fat,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.data});
  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final weekStart = AppDateUtils.startOfWeek(DateTime.now());
    final spots = List.generate(7, (i) {
      final day = weekStart.add(Duration(days: i));
      final dayKey = AppDateUtils.startOfDay(day);
      final calories = data.weeklyCalories[dayKey] ?? 0;
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: calories,
            color: AppColors.primary,
            width: 16,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ],
      );
    });

    final maxY = data.weeklyCalories.values.fold<double>(
          0,
          (a, b) => a > b ? a : b,
        ) *
        1.2;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Calories',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                maxY: maxY > 0 ? maxY : 2000,
                barGroups: spots,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final day = weekStart.add(Duration(days: value.toInt()));
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            AppDateUtils.formatShortDay(day),
                            style: const TextStyle(fontSize: 11),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionItem(Icons.camera_alt_rounded, 'Scan Food', '/camera'),
      _ActionItem(Icons.search_rounded, 'Search Food', '/food-search'),
      _ActionItem(Icons.history_rounded, 'History', '/history'),
      _ActionItem(Icons.water_drop_rounded, 'Water', '/water'),
      _ActionItem(Icons.show_chart_rounded, 'Progress', '/analytics'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: Responsive.isTablet(context) ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: actions
              .map((a) => GlassCard(
                    onTap: () => context.push(a.route),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(a.icon, color: AppColors.primary, size: 28),
                        const SizedBox(height: 8),
                        Text(a.label, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

class _ActionItem {
  const _ActionItem(this.icon, this.label, this.route);
  final IconData icon;
  final String label;
  final String route;
}
