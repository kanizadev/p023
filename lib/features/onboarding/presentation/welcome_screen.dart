import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p023/core/constants/app_constants.dart';
import 'package:p023/core/theme/app_colors.dart';
import 'package:p023/domain/entities/user_profile.dart';
import 'package:p023/features/profile/providers/profile_provider.dart';
import 'package:p023/shared/providers/providers.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _nameController = TextEditingController();
  final _calorieController =
      TextEditingController(text: '${AppConstants.defaultCalorieGoal}');
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _calorieController.dispose();
    super.dispose();
  }

  Future<void> _getStarted() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final userId = ref.read(currentUserIdProvider);
      final profile = UserProfile(
        id: userId,
        name: name,
        calorieGoal:
            int.tryParse(_calorieController.text) ?? AppConstants.defaultCalorieGoal,
        waterGoalMl: AppConstants.defaultWaterGoalMl,
      );
      await ref.read(profileRepositoryProvider).upsertProfile(profile);
      await ref.read(guestUserServiceProvider).completeOnboarding();
      ref.invalidate(profileProvider);
      if (mounted) context.go('/home');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(Icons.restaurant_menu_rounded,
                  size: 72, color: AppColors.primary),
              const SizedBox(height: 24),
              Text(
                'Welcome to ${AppConstants.appName}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Track your nutrition instantly — no account needed. '
                'Just tell us your name and daily goal to get started.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Your Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _calorieController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Daily Calorie Goal',
                  prefixIcon: Icon(Icons.local_fire_department_outlined),
                  suffixText: 'kcal',
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: _isSaving ? null : _getStarted,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Get Started'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _isSaving
                    ? null
                    : () async {
                        await ref
                            .read(guestUserServiceProvider)
                            .completeOnboarding();
                        if (mounted) context.go('/home');
                      },
                child: const Text('Skip for now'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
