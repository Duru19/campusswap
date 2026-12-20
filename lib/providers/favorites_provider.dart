import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/favorite_service.dart';

/// The signed-in user's saved listing ids.
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._service);

  final FavoriteService _service;
  StreamSubscription<Set<String>>? _sub;

  String? _uid;
  Set<String> _ids = {};
  bool _loading = false;
  String? _error;

  Set<String> get ids => _ids;
  bool get isLoading => _loading;
  String? get error => _error;

  bool isFavorite(String listingId) => _ids.contains(listingId);

  /// Called by ChangeNotifierProxyProvider; must not notify.
  void updateUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;
    _ids = {};
    _error = null;
    _loading = uid != null;
    if (uid != null) _listen(uid);
  }

  void _listen(String uid) {
    _sub = _service.watchFavoriteIds(uid).listen(
      (ids) {
        _ids = ids;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _loading = false;
        _error = 'Could not load favorites.';
        notifyListeners();
      },
    );
  }

  void retry() {
    final uid = _uid;
    if (uid == null) return;
    _sub?.cancel();
    _loading = true;
    _error = null;
    notifyListeners();
    _listen(uid);
  }

  /// Returns true if the item is now a favorite.
  Future<bool> toggle(String listingId) async {
    final uid = _uid;
    if (uid == null) return false;
    if (_ids.contains(listingId)) {
      await _service.remove(uid, listingId);
      return false;
    }
    await _service.add(uid, listingId);
    return true;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
