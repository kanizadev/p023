import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/domain/entities/user_profile.dart';
import 'package:p023/shared/providers/providers.dart';

final profileProvider =
    AsyncNotifierProvider<ProfileNotifier, UserProfile?>(ProfileNotifier.new);

class ProfileNotifier extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return null;
    return ref.read(profileRepositoryProvider).getProfile(userId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final userId = ref.read(currentUserIdProvider);
      if (userId == null) return null;
      return ref.read(profileRepositoryProvider).getProfile(userId);
    });
  }

  Future<void> updateProfile(UserProfile profile) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(profileRepositoryProvider).upsertProfile(profile);
    });
  }
}
