import 'package:p023/domain/entities/user_profile.dart';

abstract class AuthRepository {
  Stream<bool> get authStateChanges;
  String? get currentUserId;
  Future<void> signIn({required String email, required String password});
  Future<void> signUp({required String email, required String password});
  Future<void> signOut();
  Future<void> resetPassword(String email);
}

abstract class ProfileRepository {
  Future<UserProfile?> getProfile(String userId);
  Future<UserProfile> upsertProfile(UserProfile profile);
  Future<String> uploadAvatar(String userId, String filePath);
}
