import 'package:flutter/foundation.dart';

import '../services/recent_search_service.dart';

/// The signed-in user's recent searches, restored after a restart.
class SearchHistoryProvider extends ChangeNotifier {
  SearchHistoryProvider(this._service);

  final RecentSearchService _service;

  String? _uid;
  List<String> _items = [];

  List<String> get items => _items;

  /// Called by ChangeNotifierProxyProvider; must not notify here.
  void updateUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _items = [];
    if (uid != null) _load(uid);
  }

  Future<void> _load(String uid) async {
    try {
      final items = await _service.load(uid);
      if (_uid != uid) return;
      _items = items;
      notifyListeners();
    } catch (_) {
      // Keep the empty list if saved data cannot be read.
    }
  }

  Future<void> add(String query) async {
    final uid = _uid;
    if (uid == null || query.trim().isEmpty) return;
    _items = await _service.add(uid, query);
    notifyListeners();
  }

  Future<void> clear() async {
    final uid = _uid;
    if (uid == null) return;
    await _service.clear(uid);
    _items = [];
    notifyListeners();
  }
}
