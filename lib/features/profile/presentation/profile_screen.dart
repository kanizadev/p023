import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:p023/core/constants/app_constants.dart';
import 'package:p023/core/theme/app_colors.dart';
import 'package:p023/domain/entities/user_profile.dart';
import 'package:p023/features/profile/providers/profile_provider.dart';
import 'package:p023/shared/providers/providers.dart';
import 'package:p023/shared/widgets/glass_card.dart';
import 'package:p023/shared/widgets/loading_view.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isEditing = false;
  bool _isSaving = false;

  late TextEditingController _name;
  late TextEditingController _age;
  late TextEditingController _height;
  late TextEditingController _weight;
  late TextEditingController _goalWeight;
  late TextEditingController _calorieGoal;
  late TextEditingController _waterGoal;
  String? _gender;
  String? _activityLevel;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    _goalWeight.dispose();
    _calorieGoal.dispose();
    _waterGoal.dispose();
    super.dispose();
  }

  void _initControllers(UserProfile? profile) {
    _name = TextEditingController(text: profile?.name ?? '');
    _age = TextEditingController(text: profile?.age?.toString() ?? '');
    _height = TextEditingController(text: profile?.height?.toString() ?? '');
    _weight = TextEditingController(text: profile?.weight?.toString() ?? '');
    _goalWeight =
        TextEditingController(text: profile?.goalWeight?.toString() ?? '');
    _calorieGoal =
        TextEditingController(text: profile?.calorieGoal?.toString() ?? '');
    _waterGoal =
        TextEditingController(text: profile?.waterGoalMl?.toString() ?? '');
    _gender = profile?.gender;
    _activityLevel = profile?.activityLevel;
  }

  Future<void> _pickAvatar(String userId) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final url = await ref
        .read(profileRepositoryProvider)
        .uploadAvatar(userId, image.path);

    final profile = ref.read(profileProvider).valueOrNull;
    if (profile != null) {
      await ref.read(profileProvider.notifier).updateProfile(
            profile.copyWith(avatarUrl: url),
          );
    }
  }

  Future<void> _saveProfile(String userId) async {
    setState(() => _isSaving = true);
    try {
      final profile = UserProfile(
        id: userId,
        name: _name.text,
        age: int.tryParse(_age.text),
        gender: _gender,
        height: double.tryParse(_height.text),
        weight: double.tryParse(_weight.text),
        goalWeight: double.tryParse(_goalWeight.text),
        activityLevel: _activityLevel,
        calorieGoal: int.tryParse(_calorieGoal.text),
        waterGoalMl: int.tryParse(_waterGoal.text),
        avatarUrl: ref.read(profileProvider).valueOrNull?.avatarUrl,
      );
      await ref.read(profileProvider.notifier).updateProfile(profile);
      setState(() => _isEditing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _logout() async {
    await ref.read(authRepositoryProvider).signOut();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final userId = ref.watch(currentUserIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                _initControllers(profile.valueOrNull);
                setState(() => _isEditing = true);
              },
            ),
        ],
      ),
      body: profile.when(
        loading: () => const LoadingView(),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (data) {
          if (!_isEditing && userId != null) {
            _initControllers(data);
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: GestureDetector(
                  onTap: userId != null ? () => _pickAvatar(userId) : null,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    backgroundImage: data?.avatarUrl != null
                        ? CachedNetworkImageProvider(data!.avatarUrl!)
                        : null,
                    child: data?.avatarUrl == null
                        ? const Icon(Icons.person, size: 50)
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  data?.name ?? 'Set up your profile',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const SizedBox(height: 24),
              if (_isEditing) ...[
                _buildField('Name', _name),
                _buildField('Age', _age, isNumber: true),
                DropdownButtonFormField<String>(
                  value: _gender,
                  decoration: const InputDecoration(labelText: 'Gender'),
                  items: AppConstants.genders
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => setState(() => _gender = v),
                ),
                const SizedBox(height: 12),
                _buildField('Height (cm)', _height, isNumber: true),
                _buildField('Weight (kg)', _weight, isNumber: true),
                _buildField('Goal Weight (kg)', _goalWeight, isNumber: true),
                DropdownButtonFormField<String>(
                  value: _activityLevel,
                  decoration: const InputDecoration(labelText: 'Activity Level'),
                  items: AppConstants.activityLevels
                      .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                      .toList(),
                  onChanged: (v) => setState(() => _activityLevel = v),
                ),
                const SizedBox(height: 12),
                _buildField('Daily Calorie Goal', _calorieGoal, isNumber: true),
                _buildField('Water Goal (ml)', _waterGoal, isNumber: true),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isSaving || userId == null
                      ? null
                      : () => _saveProfile(userId),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Profile'),
                ),
                TextButton(
                  onPressed: () => setState(() => _isEditing = false),
                  child: const Text('Cancel'),
                ),
              ] else ...[
                GlassCard(
                  child: Column(
                    children: [
                      _InfoRow('Age', '${data?.age ?? '-'}'),
                      _InfoRow('Gender', data?.gender ?? '-'),
                      _InfoRow('Height', '${data?.height ?? '-'} cm'),
                      _InfoRow('Weight', '${data?.weight ?? '-'} kg'),
                      _InfoRow('Goal Weight', '${data?.goalWeight ?? '-'} kg'),
                      _InfoRow('Activity', data?.activityLevel ?? '-'),
                      _InfoRow(
                        'Calorie Goal',
                        '${data?.calorieGoal ?? AppConstants.defaultCalorieGoal} kcal',
                      ),
                      _InfoRow(
                        'Water Goal',
                        '${data?.waterGoalMl ?? AppConstants.defaultWaterGoalMl} ml',
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 32),
              OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text('Sign Out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  side: const BorderSide(color: AppColors.accent),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller,
      {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
