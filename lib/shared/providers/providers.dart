import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/core/network/connectivity_service.dart';
import 'package:p023/core/services/guest_user_service.dart';
import 'package:p023/data/datasources/local/local_storage_service.dart';
import 'package:p023/data/datasources/remote/ai_vision_service.dart';
import 'package:p023/data/repositories/ai_repository_impl.dart';
import 'package:p023/data/repositories/local_meal_repository_impl.dart';
import 'package:p023/data/repositories/local_profile_repository_impl.dart';
import 'package:p023/data/repositories/local_water_repository_impl.dart';
import 'package:p023/data/repositories/local_weight_repository_impl.dart';
import 'package:p023/domain/repositories/ai_repository.dart';
import 'package:p023/domain/repositories/auth_repository.dart';
import 'package:p023/domain/repositories/meal_repository.dart';
import 'package:p023/domain/repositories/water_repository.dart';
import 'package:p023/domain/repositories/weight_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden');
});

final guestUserIdProvider = Provider<String>((ref) {
  throw UnimplementedError('guestUserIdProvider must be overridden');
});

final guestUserServiceProvider = Provider<GuestUserService>((ref) {
  return GuestUserService(ref.watch(sharedPreferencesProvider));
});

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService(Connectivity());
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService(ref.watch(sharedPreferencesProvider));
});

final aiVisionServiceProvider = Provider<AiVisionService>((ref) {
  return AiVisionService();
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return LocalProfileRepositoryImpl(ref.watch(localStorageServiceProvider));
});

final mealRepositoryProvider = Provider<MealRepository>((ref) {
  return LocalMealRepositoryImpl(
    ref.watch(localStorageServiceProvider),
    () => ref.read(currentUserIdProvider),
  );
});

final waterRepositoryProvider = Provider<WaterRepository>((ref) {
  return LocalWaterRepositoryImpl(
    ref.watch(localStorageServiceProvider),
    () => ref.read(currentUserIdProvider),
  );
});

final weightRepositoryProvider = Provider<WeightRepository>((ref) {
  return LocalWeightRepositoryImpl(ref.watch(localStorageServiceProvider));
});

final aiRepositoryProvider = Provider<AiRepository>((ref) {
  return AiRepositoryImpl(ref.watch(aiVisionServiceProvider));
});

final currentUserIdProvider = Provider<String>((ref) {
  return ref.watch(guestUserIdProvider);
});
