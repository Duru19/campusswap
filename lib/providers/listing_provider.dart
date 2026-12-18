import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/listing.dart';
import '../services/listing_service.dart';

/// Shared list of listings. Every screen that shows listings reads it
/// from here, so a change on one screen appears on all of them.
class ListingProvider extends ChangeNotifier {
  ListingProvider(this._service);

  final ListingService _service;
  StreamSubscription<List<Listing>>? _sub;

  String? _uid;
  List<Listing> _listings = [];
  bool _loading = false;
  String? _error;

  List<Listing> get listings => _listings;
  bool get isLoading => _loading;
  String? get error => _error;

  List<Listing> get activeListings =>
      _listings.where((item) => !item.sold).toList();

  List<Listing> listingsOf(String sellerId, {required bool sold}) {
    return _listings
        .where((item) => item.sellerId == sellerId && item.sold == sold)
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
    _listings = [];
    _error = null;
    _loading = uid != null;
    if (uid != null) _listen();
  }

  void _listen() {
    _sub = _service.watchListings().listen(
      (items) {
        _listings = items;
        _loading = false;
        _error = null;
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

  Future<void> create(Listing listing) {
    return _service.create(listing.copyWith(createdAt: DateTime.now()));
  }

  Future<void> update(Listing listing) => _service.update(listing);

  Future<void> delete(String id) => _service.delete(id);

  Future<void> markSold(String id, String buyerEmail) =>
      _service.markSold(id, buyerEmail);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
