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
    _pending.clear();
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

  // Listing ids whose change is still being saved. Used to ignore repeated
  // quick taps on the heart.
  final Set<String> _pending = {};

  bool isPending(String listingId) => _pending.contains(listingId);

  /// Adds or removes a favorite. Returns null if a change for this listing
  /// is still running, otherwise whether it was added and whether the
  /// server confirmed it (false = saved offline, will sync later).
  Future<({bool added, bool synced})?> toggle(String listingId) async {
    final uid = _uid;
    if (uid == null || _pending.contains(listingId)) return null;
    _pending.add(listingId);

    final adding = !_ids.contains(listingId);
    // Show the change at once; the Firestore stream confirms it.
    _ids = adding ? {..._ids, listingId} : ({..._ids}..remove(listingId));
    notifyListeners();

    try {
      final synced = adding
          ? await _service.add(uid, listingId)
          : await _service.remove(uid, listingId);
      return (added: adding, synced: synced);
    } catch (_) {
      // Undo the change on the screen.
      _ids = adding ? ({..._ids}..remove(listingId)) : {..._ids, listingId};
      rethrow;
    } finally {
      _pending.remove(listingId);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
