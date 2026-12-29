import 'package:shared_preferences/shared_preferences.dart';

class PrefsHelper {
  static const _onboardingCompletedKey = 'onboardingCompleted';
  static const _deletedAccountSessionBlockedKey =
      'deletedAccountSessionBlocked';
  static late SharedPreferences _prefs;
  static bool _initialized = false;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  static bool hasCompletedOnboarding() =>
      _prefs.getBool(_onboardingCompletedKey) ?? false;

  static Future<bool> setOnboardingCompleted() =>
      _prefs.setBool(_onboardingCompletedKey, true);

  static Future<void> setToken(String token) async {
    await _prefs.setString('token', token);
  }

  String? getToken() {
    return _prefs.getString('token');
  }

  static Future<void> setBoolOtp(bool otp) async {
    await _prefs.setBool('boolOtp', otp);
  }

  static bool getBoolOtp() {
    return _prefs.getBool('boolOtp') ?? false;
  }

  static bool isDeletedAccountSessionBlocked() =>
      _initialized &&
      (_prefs.getBool(_deletedAccountSessionBlockedKey) ?? false);

  static Future<bool> blockDeletedAccountSession() async {
    if (!_initialized) await init();
    return _prefs.setBool(_deletedAccountSessionBlockedKey, true);
  }

  static Future<bool> unblockDeletedAccountSession() async {
    if (!_initialized) await init();
    return _prefs.remove(_deletedAccountSessionBlockedKey);
  }
}
