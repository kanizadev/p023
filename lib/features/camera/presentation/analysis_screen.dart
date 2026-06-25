import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p023/core/constants/app_constants.dart';
import 'package:p023/core/theme/app_colors.dart';
import 'package:p023/domain/entities/food_analysis.dart';
import 'package:p023/domain/entities/meal.dart';
import 'package:p023/domain/entities/meal_item.dart';
import 'package:p023/features/camera/providers/camera_provider.dart';
import 'package:p023/features/dashboard/providers/dashboard_provider.dart';
import 'package:p023/shared/providers/providers.dart';
import 'package:p023/shared/widgets/glass_card.dart';
import 'package:p023/shared/widgets/loading_view.dart';
import 'package:p023/shared/widgets/macro_chip.dart';
import 'package:uuid/uuid.dart';

class AnalysisScreen extends ConsumerStatefulWidget {
  const AnalysisScreen({super.key});

  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  String _mealType = 'lunch';
  bool _isSaving = false;
  FoodAnalysis? _editableAnalysis;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(foodScanProvider);
      if (state.analysis == null && state.status != CameraState.analyzing) {
        ref.read(foodScanProvider.notifier).analyzeImage();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(foodScanProvider);

    ref.listen(foodScanProvider, (prev, next) {
      if (next.analysis != null && _editableAnalysis == null) {
        setState(() => _editableAnalysis = next.analysis);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Calorie Scan'),
        actions: [
          if (_editableAnalysis != null)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _addFood,
            ),
        ],
      ),
      body: scanState.status == CameraState.analyzing
          ? const LoadingView(message: 'AI is counting calories...')
          : scanState.status == CameraState.error
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          size: 48, color: Colors.red.shade300),
                      const SizedBox(height: 16),
                      Text(
                        'Could not detect calories',
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        scanState.error ?? 'Analysis failed',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () =>
                            ref.read(foodScanProvider.notifier).analyzeImage(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                      ),
                    ],
                  ),
                )
              : _editableAnalysis == null
                  ? const LoadingView()
                  : _buildResults(scanState),
    );
  }

  Widget _buildResults(FoodScanState scanState) {
    final analysis = _editableAnalysis!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (scanState.imageBytes != null)
            Hero(
              tag: 'food_image',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.memory(
                  scanState.imageBytes!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          const SizedBox(height: 20),
          GlassCard(
            child: Column(
              children: [
                Text(
                  '${analysis.totalCalories.toInt()} kcal',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    MacroChip(
                      label: 'Protein',
                      value: '${analysis.totalProtein.toInt()}',
                      unit: 'g',
                      color: AppColors.protein,
                    ),
                    const SizedBox(width: 8),
                    MacroChip(
                      label: 'Carbs',
                      value: '${analysis.totalCarbs.toInt()}',
                      unit: 'g',
                      color: AppColors.carbs,
                    ),
                    const SizedBox(width: 8),
                    MacroChip(
                      label: 'Fat',
                      value: '${analysis.totalFat.toInt()}',
                      unit: 'g',
                      color: AppColors.fat,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Detected Foods',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          ...analysis.foods.asMap().entries.map((entry) {
            final index = entry.key;
            final food = entry.value;
            return _FoodItemCard(
              food: food,
              onEdit: () => _editFood(index, food),
              onDelete: () => _removeFood(index),
            );
          }),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            value: _mealType,
            decoration: const InputDecoration(labelText: 'Meal Type'),
            items: AppConstants.mealTypes
                .map((t) => DropdownMenuItem(
                      value: t,
                      child: Text(t[0].toUpperCase() + t.substring(1)),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _mealType = v ?? 'lunch'),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isSaving ? null : () => _saveMeal(scanState),
            child: _isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save Meal'),
          ),
        ],
      ),
    );
  }

  void _recalculateTotals() {
    final foods = _editableAnalysis!.foods;
    setState(() {
      _editableAnalysis = _editableAnalysis!.copyWith(
        totalCalories: foods.fold<double>(0, (s, f) => s + f.calories),
        totalProtein: foods.fold<double>(0, (s, f) => s + f.protein),
        totalCarbs: foods.fold<double>(0, (s, f) => s + f.carbs),
        totalFat: foods.fold<double>(0, (s, f) => s + f.fat),
      );
    });
  }

  Future<void> _editFood(int index, MealItem food) async {
    final result = await showDialog<MealItem>(
      context: context,
      builder: (context) => _FoodEditDialog(food: food),
    );
    if (result != null) {
      final foods = List<MealItem>.from(_editableAnalysis!.foods);
      foods[index] = result;
      setState(() => _editableAnalysis = _editableAnalysis!.copyWith(foods: foods));
      _recalculateTotals();
    }
  }

  void _removeFood(int index) {
    final foods = List<MealItem>.from(_editableAnalysis!.foods);
    foods.removeAt(index);
    setState(() => _editableAnalysis = _editableAnalysis!.copyWith(foods: foods));
    _recalculateTotals();
  }

  Future<void> _addFood() async {
    final result = await showDialog<MealItem>(
      context: context,
      builder: (context) => _FoodEditDialog(
        food: const MealItem(
          foodName: '',
          grams: 100,
          calories: 0,
          protein: 0,
          carbs: 0,
          fat: 0,
        ),
      ),
    );
    if (result != null) {
      final foods = [..._editableAnalysis!.foods, result];
      setState(() => _editableAnalysis = _editableAnalysis!.copyWith(foods: foods));
      _recalculateTotals();
    }
  }

  Future<void> _saveMeal(FoodScanState scanState) async {
    final userId = ref.read(currentUserIdProvider);
    if (_editableAnalysis == null) return;

    setState(() => _isSaving = true);
    try {
      final analysis = _editableAnalysis!;
      final meal = Meal(
        id: const Uuid().v4(),
        userId: userId,
        imageUrl: scanState.uploadedUrl,
        mealType: _mealType,
        totalCalories: analysis.totalCalories,
        totalProtein: analysis.totalProtein,
        totalCarbs: analysis.totalCarbs,
        totalFat: analysis.totalFat,
        createdAt: DateTime.now(),
        items: analysis.foods,
      );

      await ref.read(mealRepositoryProvider).createMeal(meal);
      ref.invalidate(dashboardProvider);
      ref.read(foodScanProvider.notifier).reset();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Meal saved successfully!')),
        );
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

class _FoodItemCard extends StatelessWidget {
  const _FoodItemCard({
    required this.food,
    required this.onEdit,
    required this.onDelete,
  });

  final MealItem food;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(food.foodName),
        subtitle: Text(
          '${food.grams.toInt()}g · ${food.calories.toInt()} kcal · '
          'P:${food.protein.toInt()}g C:${food.carbs.toInt()}g F:${food.fat.toInt()}g',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit_outlined), onPressed: onEdit),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _FoodEditDialog extends StatefulWidget {
  const _FoodEditDialog({required this.food});
  final MealItem food;

  @override
  State<_FoodEditDialog> createState() => _FoodEditDialogState();
}

class _FoodEditDialogState extends State<_FoodEditDialog> {
  late final TextEditingController _name;
  late final TextEditingController _grams;
  late final TextEditingController _calories;
  late final TextEditingController _protein;
  late final TextEditingController _carbs;
  late final TextEditingController _fat;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.food.foodName);
    _grams = TextEditingController(text: widget.food.grams.toString());
    _calories = TextEditingController(text: widget.food.calories.toString());
    _protein = TextEditingController(text: widget.food.protein.toString());
    _carbs = TextEditingController(text: widget.food.carbs.toString());
    _fat = TextEditingController(text: widget.food.fat.toString());
  }

  @override
  void dispose() {
    _name.dispose();
    _grams.dispose();
    _calories.dispose();
    _protein.dispose();
    _carbs.dispose();
    _fat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Food'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Food Name'),
            ),
            TextField(
              controller: _grams,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Grams'),
            ),
            TextField(
              controller: _calories,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Calories'),
            ),
            TextField(
              controller: _protein,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Protein (g)'),
            ),
            TextField(
              controller: _carbs,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Carbs (g)'),
            ),
            TextField(
              controller: _fat,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Fat (g)'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(
              context,
              MealItem(
                foodName: _name.text,
                grams: double.tryParse(_grams.text) ?? 0,
                calories: double.tryParse(_calories.text) ?? 0,
                protein: double.tryParse(_protein.text) ?? 0,
                carbs: double.tryParse(_carbs.text) ?? 0,
                fat: double.tryParse(_fat.text) ?? 0,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
