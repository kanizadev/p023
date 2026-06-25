import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/core/network/connectivity_service.dart';
import 'package:p023/data/datasources/local/cache_service.dart';
import 'package:p023/data/datasources/remote/ai_vision_service.dart';
import 'package:p023/data/datasources/remote/supabase_auth_datasource.dart';
import 'package:p023/data/datasources/remote/supabase_meal_datasource.dart';
import 'package:p023/data/datasources/remote/supabase_water_datasource.dart';
import 'package:p023/data/datasources/remote/supabase_weight_datasource.dart';
import 'package:p023/data/repositories/ai_repository_impl.dart';
import 'package:p023/data/repositories/auth_repository_impl.dart';
import 'package:p023/data/repositories/meal_repository_impl.dart';
import 'package:p023/data/repositories/water_repository_impl.dart';
import 'package:p023/data/repositories/weight_repository_impl.dart';
import 'package:p023/domain/repositories/ai_repository.dart';
import 'package:p023/domain/repositories/auth_repository.dart';
import 'package:p023/domain/repositories/meal_repository.dart';
import 'package:p023/domain/repositories/water_repository.dart';
import 'package:p023/domain/repositories/weight_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden');
});

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService(Connectivity());
});

final cacheServiceProvider = Provider<CacheService>((ref) {
  return CacheService(ref.watch(sharedPreferencesProvider));
});

final authDatasourceProvider = Provider<SupabaseAuthDatasource>((ref) {
  return SupabaseAuthDatasource(ref.watch(supabaseClientProvider));
});

final profileDatasourceProvider = Provider<SupabaseProfileDatasource>((ref) {
  return SupabaseProfileDatasource(ref.watch(supabaseClientProvider));
});

final mealDatasourceProvider = Provider<SupabaseMealDatasource>((ref) {
  return SupabaseMealDatasource(ref.watch(supabaseClientProvider));
});

final waterDatasourceProvider = Provider<SupabaseWaterDatasource>((ref) {
  return SupabaseWaterDatasource(ref.watch(supabaseClientProvider));
});

final weightDatasourceProvider = Provider<SupabaseWeightDatasource>((ref) {
  return SupabaseWeightDatasource(ref.watch(supabaseClientProvider));
});

final aiVisionServiceProvider = Provider<AiVisionService>((ref) {
  return AiVisionService();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authDatasourceProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(ref.watch(profileDatasourceProvider));
});

final mealRepositoryProvider = Provider<MealRepository>((ref) {
  return MealRepositoryImpl(
    ref.watch(mealDatasourceProvider),
    ref.watch(cacheServiceProvider),
    ref.watch(connectivityServiceProvider),
  );
});

final waterRepositoryProvider = Provider<WaterRepository>((ref) {
  return WaterRepositoryImpl(ref.watch(waterDatasourceProvider));
});

final weightRepositoryProvider = Provider<WeightRepository>((ref) {
  return WeightRepositoryImpl(ref.watch(weightDatasourceProvider));
});

final aiRepositoryProvider = Provider<AiRepository>((ref) {
  return AiRepositoryImpl(ref.watch(aiVisionServiceProvider));
});

final authStateProvider = StreamProvider<bool>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(authRepositoryProvider).currentUserId;
});
