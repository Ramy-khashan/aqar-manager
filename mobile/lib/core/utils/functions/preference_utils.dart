import 'package:shared_preferences/shared_preferences.dart';

class PreferenceUtils {
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get prefs {
    final value = _prefs;
    if (value == null) {
      throw StateError('PreferenceUtils not initialized');
    }
    return value;
  }

  String? getString(String key) => prefs.getString(key);
  Future<bool> setString(String key, String value) => prefs.setString(key, value);
  bool getBool(String key) => prefs.getBool(key) ?? false;
  Future<bool> setBool(String key, bool value) => prefs.setBool(key, value);
}
