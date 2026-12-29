import 'package:shared_preferences/shared_preferences.dart';

/// Small settings and app state saved on the device with Shared Preferences.
/// Per-user values use the user's uid in the key, so another user on the
/// same device never sees them. Wrong or missing values fall back to safe
/// defaults instead of crashing.
class SettingsService {
  static const _darkModeKey = 'dark_mode';
  static const _homeCategoryKey = 'home_category';
  static const tabCount = 5;

  static const homeCategories = [
    'All',
    'Books',
    'Electronics',
    'Furniture',
    'Clothing',
  ];

  String _lastTabKey(String uid) => 'last_tab_$uid';
  String _lastSyncedKey(String uid) => 'last_synced_$uid';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<bool> loadDarkMode() async {
    final prefs = await _prefs;
    final value = prefs.get(_darkModeKey);
    return value is bool ? value : false;
  }

  Future<void> saveDarkMode(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_darkModeKey, value);
  }

  Future<String> loadHomeCategory() async {
    final prefs = await _prefs;
    final value = prefs.get(_homeCategoryKey);
    return value is String && homeCategories.contains(value) ? value : 'All';
  }

  Future<void> saveHomeCategory(String value) async {
    final prefs = await _prefs;
    await prefs.setString(_homeCategoryKey, value);
  }

  /// The bottom navigation tab the user had open last time (0 = Home).
  Future<int> loadLastTab(String uid) async {
    final prefs = await _prefs;
    final value = prefs.get(_lastTabKey(uid));
    if (value is int && value >= 0 && value < tabCount) return value;
    return 0;
  }

  Future<void> saveLastTab(String uid, int tab) async {
    if (tab < 0 || tab >= tabCount) return;
    final prefs = await _prefs;
    await prefs.setInt(_lastTabKey(uid), tab);
  }

  /// When the listings were last loaded from the server.
  Future<DateTime?> loadLastSynced(String uid) async {
    final prefs = await _prefs;
    final value = prefs.get(_lastSyncedKey(uid));
    if (value is! int || value <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(value);
  }

  Future<void> saveLastSynced(String uid, DateTime time) async {
    final prefs = await _prefs;
    await prefs.setInt(_lastSyncedKey(uid), time.millisecondsSinceEpoch);
  }
}
