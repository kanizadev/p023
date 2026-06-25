import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/core/constants/app_constants.dart';
import 'package:p023/core/theme/app_colors.dart';
import 'package:p023/core/utils/responsive.dart';
import 'package:p023/features/water/providers/water_provider.dart';
import 'package:p023/shared/widgets/error_view.dart';
import 'package:p023/shared/widgets/glass_card.dart';
import 'package:p023/shared/widgets/loading_view.dart';
import 'package:p023/shared/widgets/progress_ring.dart';

class WaterTrackerScreen extends ConsumerWidget {
  const WaterTrackerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final water = ref.watch(waterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Water Tracker')),
      body: water.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.read(waterProvider.notifier).refresh(),
        ),
        data: (state) => RefreshIndicator(
          onRefresh: () => ref.read(waterProvider.notifier).refresh(),
          child: ListView(
            padding: Responsive.pagePadding(context),
            children: [
              GlassCard(
                child: Column(
                  children: [
                    ProgressRing(
                      progress: state.progress,
                      size: 160,
                      color: AppColors.primary,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.water_drop, color: AppColors.water),
                          Text(
                            '${state.totalMl} ml',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text('/ ${state.goalMl} ml'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${state.glasses} glasses consumed',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Quick Add',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _WaterButton(
                    label: '1 Glass',
                    amount: AppConstants.glassSizeMl,
                    onTap: () => ref
                        .read(waterProvider.notifier)
                        .addWater(AppConstants.glassSizeMl),
                  ),
                  const SizedBox(width: 12),
                  _WaterButton(
                    label: '2 Glasses',
                    amount: AppConstants.glassSizeMl * 2,
                    onTap: () => ref
                        .read(waterProvider.notifier)
                        .addWater(AppConstants.glassSizeMl * 2),
                  ),
                  const SizedBox(width: 12),
                  _WaterButton(
                    label: '500ml',
                    amount: 500,
                    onTap: () =>
                        ref.read(waterProvider.notifier).addWater(500),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (state.logs.isNotEmpty) ...[
                Text(
                  'Today\'s Log',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                ...state.logs.map(
                  (log) => ListTile(
                    leading: const Icon(Icons.water_drop, color: AppColors.water),
                    title: Text('${log.amountMl} ml'),
                    subtitle: Text(
                      '${log.createdAt.hour}:${log.createdAt.minute.toString().padLeft(2, '0')}',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WaterButton extends StatelessWidget {
  const _WaterButton({
    required this.label,
    required this.amount,
    required this.onTap,
  });

  final String label;
  final int amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.water.withValues(alpha: 0.2),
          foregroundColor: AppColors.primaryDark,
        ),
        child: Text(label),
      ),
    );
  }
}
