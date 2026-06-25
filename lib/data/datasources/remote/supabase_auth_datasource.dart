import 'dart:io';

import 'package:p023/core/errors/app_exception.dart';
import 'package:p023/data/models/user_profile_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthDatasource {
  SupabaseAuthDatasource(this._client);

  final SupabaseClient _client;

  Stream<bool> get authStateChanges =>
      _client.auth.onAuthStateChange.map((event) => event.session != null);

  String? get currentUserId => _client.auth.currentUser?.id;

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      throw AppAuthException(e.toString());
    }
  }

  Future<void> signUp({required String email, required String password}) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );
      final userId = response.user?.id;
      if (userId != null) {
        await _client.from('profiles').upsert({'id': userId});
      }
    } catch (e) {
      throw AppAuthException(e.toString());
    }
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw AppAuthException(e.toString());
    }
  }
}

class SupabaseProfileDatasource {
  SupabaseProfileDatasource(this._client);

  final SupabaseClient _client;

  Future<UserProfileModel?> getProfile(String userId) async {
    final response = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (response == null) return null;
    return UserProfileModel.fromJson(response);
  }

  Future<UserProfileModel> upsertProfile(UserProfileModel profile) async {
    final response = await _client
        .from('profiles')
        .upsert(profile.toJson())
        .select()
        .single();
    return UserProfileModel.fromJson(response);
  }

  Future<String> uploadAvatar(String userId, String filePath) async {
    final fileName = '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _client.storage
        .from('profile-images')
        .upload(fileName, File(filePath));
    return _client.storage.from('profile-images').getPublicUrl(fileName);
  }
}
