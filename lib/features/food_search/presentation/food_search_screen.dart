import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p023/core/constants/app_constants.dart';
import 'package:p023/core/theme/app_colors.dart';
import 'package:p023/domain/entities/fatsecret_food.dart';
import 'package:p023/features/food_search/providers/food_search_provider.dart';
import 'package:p023/shared/widgets/glass_card.dart';
import 'package:p023/shared/widgets/loading_view.dart';
import 'package:p023/shared/widgets/macro_chip.dart';

class FoodSearchScreen extends ConsumerStatefulWidget {
  const FoodSearchScreen({super.key});

  @override
  ConsumerState<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(foodSearchProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Food'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: !state.isConfigured
          ? _NotConfiguredView()
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            hintText: 'Search foods (e.g. chicken, apple)',
                            prefixIcon: Icon(Icons.search),
                          ),
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _search(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: state.isSearching ? null : _search,
                        child: state.isSearching
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Search'),
                      ),
                    ],
                  ),
                ),
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      state.error!,
                      style: TextStyle(color: Colors.red.shade400),
                    ),
                  ),
                if (state.isLoadingFood)
                  const Expanded(child: LoadingView(message: 'Loading food...')),
                if (!state.isLoadingFood && state.selectedFood != null)
                  Expanded(child: _FoodDetailPanel(food: state.selectedFood!)),
                if (!state.isLoadingFood && state.selectedFood == null)
                  Expanded(child: _SearchResultsList(results: state.results)),
              ],
            ),
    );
  }

  void _search() {
    ref.read(foodSearchProvider.notifier).setQuery(_searchController.text);
    ref.read(foodSearchProvider.notifier).search();
  }
}

class _NotConfiguredView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant_menu, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'FatSecret API not configured',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Add FATSECRET_CLIENT_ID and FATSECRET_CLIENT_SECRET to your .env file. '
            'See FATSECRET_SETUP.md for details.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SearchResultsList extends ConsumerWidget {
  const _SearchResultsList({required this.results});

  final List<FatSecretFood> results;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (results.isEmpty) {
      return Center(
        child: Text(
          'Search the FatSecret food database',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final food = results[index];
        return GlassCard(
          onTap: () => ref.read(foodSearchProvider.notifier).selectFood(food),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(food.displayName),
            subtitle: food.description != null
                ? Text(
                    food.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  )
                : null,
            trailing: const Icon(Icons.chevron_right),
          ),
        );
      },
    );
  }
}

class _FoodDetailPanel extends ConsumerWidget {
  const _FoodDetailPanel({required this.food});

  final FatSecretFood food;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(foodSearchProvider);
    final preview = state.previewItem;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () =>
                  ref.read(foodSearchProvider.notifier).clearSelection(),
              icon: const Icon(Icons.arrow_back),
            ),
            Expanded(
              child: Text(
                food.displayName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ],
        ),
        if (food.description != null) ...[
          const SizedBox(height: 4),
          Text(
            food.description!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: state.mealType,
          decoration: const InputDecoration(labelText: 'Meal type'),
          items: AppConstants.mealTypes
              .map((type) => DropdownMenuItem(
                    value: type,
                    child: Text(type[0].toUpperCase() + type.substring(1)),
                  ))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              ref.read(foodSearchProvider.notifier).setMealType(value);
            }
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Serving size',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        ...food.servings.map((serving) {
          final selected = state.selectedServing?.servingId == serving.servingId;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              onTap: () =>
                  ref.read(foodSearchProvider.notifier).selectServing(serving),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(serving.description),
                subtitle: Text(
                  '${serving.calories.toStringAsFixed(0)} kcal · '
                  '${serving.protein.toStringAsFixed(1)}g protein',
                ),
                trailing: selected
                    ? Icon(Icons.check_circle, color: AppColors.primary)
                    : null,
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('Quantity'),
            const Spacer(),
            IconButton(
              onPressed: state.servings > 0.5
                  ? () => ref
                      .read(foodSearchProvider.notifier)
                      .setServings(state.servings - 0.5)
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text(
              state.servings.toStringAsFixed(1),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            IconButton(
              onPressed: () => ref
                  .read(foodSearchProvider.notifier)
                  .setServings(state.servings + 0.5),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        if (preview != null) ...[
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${preview.calories.toStringAsFixed(0)} kcal',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    MacroChip(
                      label: 'Protein',
                      value: preview.protein.toStringAsFixed(1),
                      unit: 'g',
                      color: AppColors.protein,
                    ),
                    const SizedBox(width: 8),
                    MacroChip(
                      label: 'Carbs',
                      value: preview.carbs.toStringAsFixed(1),
                      unit: 'g',
                      color: AppColors.carbs,
                    ),
                    const SizedBox(width: 8),
                    MacroChip(
                      label: 'Fat',
                      value: preview.fat.toStringAsFixed(1),
                      unit: 'g',
                      color: AppColors.fat,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: state.isSaving
                  ? null
                  : () async {
                      final saved =
                          await ref.read(foodSearchProvider.notifier).saveMeal();
                      if (saved && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Meal logged!')),
                        );
                        context.go('/home');
                      }
                    },
              child: state.isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Log Meal'),
            ),
          ),
        ],
      ],
    );
  }
}
