import 'package:p023/data/datasources/local/local_storage_service.dart';
import 'package:p023/data/models/user_profile_model.dart';
import 'package:p023/domain/entities/user_profile.dart';
import 'package:p023/domain/repositories/auth_repository.dart';

class LocalProfileRepositoryImpl implements ProfileRepository {
  LocalProfileRepositoryImpl(this._storage);

  final LocalStorageService _storage;

  @override
  Future<UserProfile?> getProfile(String userId) async {
    final profile = await _storage.getProfile(userId);
    return profile?.toEntity();
  }

  @override
  Future<UserProfile> upsertProfile(UserProfile profile) async {
    final model = UserProfileModel(
      id: profile.id,
      name: profile.name,
      age: profile.age,
      gender: profile.gender,
      height: profile.height,
      weight: profile.weight,
      goalWeight: profile.goalWeight,
      activityLevel: profile.activityLevel,
      calorieGoal: profile.calorieGoal,
      avatarUrl: profile.avatarUrl,
      waterGoalMl: profile.waterGoalMl,
    );
    final saved = await _storage.saveProfile(model);
    return saved.toEntity();
  }

  @override
  Future<String> uploadAvatar(String userId, String filePath) async => filePath;
}
