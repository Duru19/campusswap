import 'package:campusswap/services/settings_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Unit tests (persistence): settings saved with Shared Preferences.
void main() {
  final service = SettingsService();

  test('dark mode is saved and loaded again', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await service.loadDarkMode(), isFalse);

    await service.saveDarkMode(true);
    expect(await service.loadDarkMode(), isTrue);
  });

  test('last tab is saved separately for each user', () async {
    SharedPreferences.setMockInitialValues({});
    await service.saveLastTab('userA', 3);

    expect(await service.loadLastTab('userA'), 3);
    expect(await service.loadLastTab('userB'), 0);
  });

  test('invalid saved values fall back to defaults instead of crashing',
      () async {
    SharedPreferences.setMockInitialValues({
      'dark_mode': 'yes',
      'home_category': 'Cars',
      'last_tab_userA': 99,
      'last_synced_userA': -5,
    });

    expect(await service.loadDarkMode(), isFalse);
    expect(await service.loadHomeCategory(), 'All');
    expect(await service.loadLastTab('userA'), 0);
    expect(await service.loadLastSynced('userA'), isNull);
  });
}
