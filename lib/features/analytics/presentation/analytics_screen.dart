import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/core/theme/app_colors.dart';
import 'package:p023/core/utils/date_utils.dart';
import 'package:p023/core/utils/responsive.dart';
import 'package:p023/features/analytics/providers/analytics_provider.dart';
import 'package:p023/shared/widgets/error_view.dart';
import 'package:p023/shared/widgets/glass_card.dart';
import 'package:p023/shared/widgets/loading_view.dart';
import 'package:p023/shared/widgets/progress_ring.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(analyticsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Progress & Analytics')),
      body: analytics.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.read(analyticsProvider.notifier).refresh(),
        ),
        data: (data) => RefreshIndicator(
          onRefresh: () => ref.read(analyticsProvider.notifier).refresh(),
          child: ListView(
            padding: Responsive.pagePadding(context),
            children: [
              _GoalProgressCard(data: data),
              const SizedBox(height: 16),
              _DailyCalorieCard(data: data),
              const SizedBox(height: 16),
              _ChartCard(
                title: 'Weekly Calories',
                data: data.weeklyCalories,
                color: AppColors.primary,
              ),
              const SizedBox(height: 16),
              _ChartCard(
                title: 'Monthly Calories',
                data: data.monthlyCalories,
                color: AppColors.secondary,
              ),
              const SizedBox(height: 16),
              _MacroCharts(data: data),
              const SizedBox(height: 16),
              _WeightSection(data: data, ref: ref),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalProgressCard extends StatelessWidget {
  const _GoalProgressCard({required this.data});
  final AnalyticsData data;

  @override
  Widget build(BuildContext context) {
    final current = data.currentWeight ?? 0;
    final goal = data.goalWeight ?? current;
    final progress = current > 0 && goal > 0
        ? (current <= goal ? current / goal : goal / current).clamp(0.0, 1.0)
        : 0.0;

    return GlassCard(
      child: Row(
        children: [
          ProgressRing(
            progress: progress,
            size: 100,
            color: AppColors.primary,
            child: const Icon(Icons.flag_outlined, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weight Goal',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text('Current: ${current.toStringAsFixed(1)} kg'),
                Text('Goal: ${goal.toStringAsFixed(1)} kg'),
                if (current > goal)
                  Text(
                    'Losing ${(current - goal).toStringAsFixed(1)} kg to go',
                    style: const TextStyle(color: AppColors.primary),
                  )
                else if (current < goal)
                  Text(
                    'Gaining ${(goal - current).toStringAsFixed(1)} kg to go',
                    style: const TextStyle(color: AppColors.carbs),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyCalorieCard extends StatelessWidget {
  const _DailyCalorieCard({required this.data});
  final AnalyticsData data;

  @override
  Widget build(BuildContext context) {
    final progress = data.calorieGoal > 0
        ? data.dailyCalories / data.calorieGoal
        : 0.0;

    return GlassCard(
      child: Column(
        children: [
          Text(
            'Today\'s Calories',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          ProgressRing(
            progress: progress,
            size: 140,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${data.dailyCalories.toInt()}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text('/ ${data.calorieGoal} kcal'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.data,
    required this.color,
  });

  final String title;
  final Map<DateTime, double> data;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return GlassCard(
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const Text('No data available'),
          ],
        ),
      );
    }

    final sorted = data.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final spots = sorted.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.value);
    }).toList();

    final maxY = sorted.fold<double>(0, (m, e) => e.value > m ? e.value : m) * 1.2;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                maxY: maxY > 0 ? maxY : 2000,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    barWidth: 3,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroCharts extends StatelessWidget {
  const _MacroCharts({required this.data});
  final AnalyticsData data;

  @override
  Widget build(BuildContext context) {
    final protein = data.dailyMacros['protein'] ?? 0;
    final carbs = data.dailyMacros['carbs'] ?? 0;
    final fat = data.dailyMacros['fat'] ?? 0;
    final total = protein + carbs + fat;

    if (total == 0) {
      return GlassCard(
        child: Column(
          children: [
            Text(
              'Macronutrient Distribution',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            const Text('No macro data today'),
          ],
        ),
      );
    }

    return GlassCard(
      child: Column(
        children: [
          Text(
            'Macronutrient Distribution',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    value: protein,
                    title: 'P\n${protein.toInt()}g',
                    color: AppColors.protein,
                    radius: 50,
                  ),
                  PieChartSectionData(
                    value: carbs,
                    title: 'C\n${carbs.toInt()}g',
                    color: AppColors.carbs,
                    radius: 50,
                  ),
                  PieChartSectionData(
                    value: fat,
                    title: 'F\n${fat.toInt()}g',
                    color: AppColors.fat,
                    radius: 50,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightSection extends StatelessWidget {
  const _WeightSection({required this.data, required this.ref});
  final AnalyticsData data;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weight History',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => _showAddWeight(context),
              ),
            ],
          ),
          if (data.weightLogs.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('No weight logs yet'),
            )
          else
            ...data.weightLogs.take(5).map(
                  (log) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${log.weight.toStringAsFixed(1)} kg'),
                    trailing: Text(AppDateUtils.formatDate(log.createdAt)),
                  ),
                ),
        ],
      ),
    );
  }

  Future<void> _showAddWeight(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Weight'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Weight (kg)',
            suffixText: 'kg',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final weight = double.tryParse(controller.text);
              if (weight != null) Navigator.pop(context, weight);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      await ref.read(analyticsProvider.notifier).addWeight(result);
    }
  }
}
