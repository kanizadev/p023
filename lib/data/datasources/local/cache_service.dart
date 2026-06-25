import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  CacheService(this._prefs);

  final SharedPreferences _prefs;

  static const _mealsPrefix = 'cached_meals_';
  static const _profilePrefix = 'cached_profile_';

  Future<void> cacheMeals(String userId, List<Map<String, dynamic>> meals) async {
    await _prefs.setString(
      '$_mealsPrefix$userId',
      jsonEncode(meals),
    );
  }

  List<Map<String, dynamic>>? getCachedMeals(String userId) {
    final data = _prefs.getString('$_mealsPrefix$userId');
    if (data == null) return null;
    final list = jsonDecode(data) as List<dynamic>;
    return list.cast<Map<String, dynamic>>();
  }

  Future<void> cacheProfile(String userId, Map<String, dynamic> profile) async {
    await _prefs.setString(
      '$_profilePrefix$userId',
      jsonEncode(profile),
    );
  }

  Map<String, dynamic>? getCachedProfile(String userId) {
    final data = _prefs.getString('$_profilePrefix$userId');
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }

  Future<void> clearUserCache(String userId) async {
    await _prefs.remove('$_mealsPrefix$userId');
    await _prefs.remove('$_profilePrefix$userId');
  }
}
