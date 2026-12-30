import 'package:shared_preferences/shared_preferences.dart';

/// Saves the user's last searches on the device (Shared Preferences),
/// separately for each user.
class RecentSearchService {
  static const maxItems = 5;

  String _key(String uid) => 'recent_searches_$uid';

  Future<List<String>> load(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.get(_key(uid));
    if (value is! List) return [];
    // Ignore anything that is not a non-empty string.
    return value
        .whereType<String>()
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .take(maxItems)
        .toList();
  }

  /// Adds [query] to the top of the list and returns the new list.
  Future<List<String>> add(String uid, String query) async {
    final text = query.trim();
    final current = await load(uid);
    if (text.isEmpty) return current;

    final updated = [
      text,
      ...current.where((item) => item.toLowerCase() != text.toLowerCase()),
    ].take(maxItems).toList();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key(uid), updated);
    return updated;
  }

  Future<void> clear(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(uid));
  }
}
