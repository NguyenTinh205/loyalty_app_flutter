import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsHelper {
  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  final SharedPreferences _prefs;

  SharedPrefsHelper(this._prefs);

  String? getAccessToken() => _prefs.getString(_accessTokenKey);
  Future<void> setAccessToken(String token) => _prefs.setString(_accessTokenKey, token);

  String? getRefreshToken() => _prefs.getString(_refreshTokenKey);
  Future<void> setRefreshToken(String token) => _prefs.setString(_refreshTokenKey, token);

  Future<void> clear() async {
    await _prefs.remove(_accessTokenKey);
    await _prefs.remove(_refreshTokenKey);
  }

  bool isBiometricEnabled() {
    return _prefs.getBool(_biometricEnabledKey) ?? false;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _prefs.setBool(_biometricEnabledKey, enabled);
  }
}
