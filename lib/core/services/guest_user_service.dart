import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class GuestUserService {
  GuestUserService(this._prefs);

  static const _guestIdKey = 'guest_user_id';
  static const _onboardingKey = 'onboarding_complete';

  final SharedPreferences _prefs;

  static Future<String> getOrCreateId(SharedPreferences prefs) async {
    var id = prefs.getString(_guestIdKey);
    if (id == null) {
      id = const Uuid().v4();
      await prefs.setString(_guestIdKey, id);
    }
    return id;
  }

  String get userId => _prefs.getString(_guestIdKey) ?? '';

  bool get hasCompletedOnboarding => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> completeOnboarding() async {
    await _prefs.setBool(_onboardingKey, true);
  }
}
