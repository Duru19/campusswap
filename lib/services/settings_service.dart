import 'package:shared_preferences/shared_preferences.dart';

/// Simple user settings saved on the device with Shared Preferences.
class SettingsService {
  static const _darkModeKey = 'dark_mode';
  static const _homeCategoryKey = 'home_category';

  Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  Future<void> saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  Future<String> loadHomeCategory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_homeCategoryKey) ?? 'All';
  }

  Future<void> saveHomeCategory(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_homeCategoryKey, value);
  }
}
