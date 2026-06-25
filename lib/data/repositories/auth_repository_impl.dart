import 'package:p023/data/datasources/remote/supabase_auth_datasource.dart';
import 'package:p023/data/models/user_profile_model.dart';
import 'package:p023/domain/entities/user_profile.dart';
import 'package:p023/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._datasource);

  final SupabaseAuthDatasource _datasource;

  @override
  Stream<bool> get authStateChanges => _datasource.authStateChanges;

  @override
  String? get currentUserId => _datasource.currentUserId;

  @override
  Future<void> signIn({required String email, required String password}) =>
      _datasource.signIn(email: email, password: password);

  @override
  Future<void> signUp({required String email, required String password}) =>
      _datasource.signUp(email: email, password: password);

  @override
  Future<void> signOut() => _datasource.signOut();

  @override
  Future<void> resetPassword(String email) =>
      _datasource.resetPassword(email);
}

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._datasource);

  final SupabaseProfileDatasource _datasource;

  @override
  Future<UserProfile?> getProfile(String userId) async {
    final model = await _datasource.getProfile(userId);
    return model?.toEntity();
  }

  @override
  Future<UserProfile> upsertProfile(UserProfile profile) async {
    final model = await _datasource.upsertProfile(
      UserProfileModel(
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
      ),
    );
    return model.toEntity();
  }

  @override
  Future<String> uploadAvatar(String userId, String filePath) =>
      _datasource.uploadAvatar(userId, filePath);
}
