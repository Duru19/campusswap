import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/listing.dart';
import '../services/listing_service.dart';
import '../services/settings_service.dart';

/// Shared list of listings. Every screen that shows listings reads it
/// from here, so a change on one screen appears on all of them.
class ListingProvider extends ChangeNotifier {
  ListingProvider(this._service, [SettingsService? settings])
      : _settings = settings ?? SettingsService();

  final ListingService _service;
  final SettingsService _settings;
  StreamSubscription<ListingsSnapshot>? _sub;

  String? _uid;
  List<Listing> _listings = [];
  bool _loading = false;
  String? _error;
  bool _fromCache = false;
  DateTime? _lastSynced;

  List<Listing> get listings => _listings;
  bool get isLoading => _loading;
  String? get error => _error;

  /// True while the list comes from the device cache (no connection).
  bool get isOffline => _fromCache;

  /// When the list was last loaded from the server.
  DateTime? get lastSynced => _lastSynced;

  List<Listing> get activeListings =>
      _listings.where((item) => !item.sold).toList();

  List<Listing> listingsOf(String sellerId, {required bool sold}) {
    return _listings
        .where((item) => item.sellerId == sellerId && item.sold == sold)
        .toList();
  }

  /// Sold listings that were bought by [email].
  List<Listing> boughtBy(String email) {
    final mail = email.toLowerCase();
    return _listings
        .where((item) => item.sold && item.buyerEmail.toLowerCase() == mail)
        .toList();
  }

  Listing? byId(String id) {
    for (final item in _listings) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Called by ChangeNotifierProxyProvider whenever the user changes.
  /// It runs during build, so it must not call notifyListeners().
  void updateUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;
    // Clear everything from the previous user.
    _listings = [];
    _error = null;
    _fromCache = false;
    _lastSynced = null;
    _loading = uid != null;
    if (uid != null) {
      _loadLastSynced(uid);
      _listen();
    }
  }

  Future<void> _loadLastSynced(String uid) async {
    final time = await _settings.loadLastSynced(uid);
    if (_uid != uid || _lastSynced != null) return;
    _lastSynced = time;
    notifyListeners();
  }

  void _listen() {
    _sub = _service.watchListings().listen(
      (snapshot) {
        _listings = snapshot.items;
        _fromCache = snapshot.fromCache;
        _loading = false;
        _error = null;
        final uid = _uid;
        if (!snapshot.fromCache && uid != null) {
          _lastSynced = DateTime.now();
          _settings.saveLastSynced(uid, _lastSynced!);
        }
        notifyListeners();
      },
      onError: (Object e) {
        _loading = false;
        _error = 'Could not load listings. Check your connection.';
        notifyListeners();
      },
    );
  }

  void retry() {
    if (_uid == null) return;
    _sub?.cancel();
    _loading = true;
    _error = null;
    notifyListeners();
    _listen();
  }

  // The write methods return true when the server confirmed the change and
  // false when it was saved offline and will sync later.

  Future<bool> create(Listing listing) {
    return _service.create(listing.copyWith(createdAt: DateTime.now()));
  }

  Future<bool> update(Listing listing) => _service.update(listing);

  Future<bool> delete(String id) => _service.delete(id);

  Future<bool> markSold(String id, String buyerEmail) =>
      _service.markSold(id, buyerEmail);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
