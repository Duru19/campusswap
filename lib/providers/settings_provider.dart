import 'package:flutter/material.dart';

import '../services/settings_service.dart';

/// Settings that are restored when the app is reopened.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._service);

  final SettingsService _service;

  bool _darkMode = false;
  String _homeCategory = 'All';

  bool get darkMode => _darkMode;
  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;
  String get homeCategory => _homeCategory;

  /// Called once in main() before the app starts.
  Future<void> load() async {
    try {
      _darkMode = await _service.loadDarkMode();
      _homeCategory = await _service.loadHomeCategory();
    } catch (_) {
      // Keep defaults if the settings cannot be read.
    }
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    await _service.saveDarkMode(value);
  }

  Future<void> setHomeCategory(String value) async {
    _homeCategory = value;
    notifyListeners();
    await _service.saveHomeCategory(value);
  }

  /// The tab the user had open last time; 0 if nothing valid is saved.
  Future<int> lastTab(String uid) async {
    try {
      return await _service.loadLastTab(uid);
    } catch (_) {
      return 0;
    }
  }

  Future<void> saveLastTab(String uid, int tab) => _service.saveLastTab(uid, tab);
}
