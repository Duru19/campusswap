import 'dart:async';

import 'package:campusswap/models/app_user.dart';
import 'package:campusswap/models/listing.dart';
import 'package:campusswap/services/auth_service.dart';
import 'package:campusswap/services/favorite_service.dart';
import 'package:campusswap/services/listing_service.dart';

// Fake services for tests. They keep everything in memory, so the tests
// never touch Firebase or the network.

class FakeAuthService extends AuthService {
  FakeAuthService({this.user});

  final AppUser? user;

  @override
  Stream<AppUser?> userChanges() => Stream.value(user);
}

class FakeListingService extends ListingService {
  final controller = StreamController<ListingsSnapshot>.broadcast();
  final List<Listing> created = [];

  /// What the next write returns: true = server confirmed, false = offline.
  bool online = true;

  @override
  Stream<ListingsSnapshot> watchListings() => controller.stream;

  @override
  Future<bool> create(Listing listing) async {
    created.add(listing);
    return online;
  }

  @override
  Future<bool> delete(String id) async => online;
}

class FakeFavoriteService extends FavoriteService {
  FakeFavoriteService([Set<String>? ids]) : ids = ids ?? {};

  final Set<String> ids;
  int addCalls = 0;

  @override
  Stream<Set<String>> watchFavoriteIds(String uid) => Stream.value({...ids});

  @override
  Future<bool> add(String uid, String listingId) async {
    addCalls++;
    ids.add(listingId);
    return true;
  }

  @override
  Future<bool> remove(String uid, String listingId) async {
    ids.remove(listingId);
    return true;
  }
}

Listing testListing(
  String id, {
  String title = 'Item',
  double price = 100,
  String category = 'Books',
  String sellerId = 'seller1',
  bool sold = false,
  String buyerEmail = '',
}) {
  return Listing(
    id: id,
    title: title,
    price: price,
    category: category,
    condition: 'Good',
    description: 'Test item',
    sellerId: sellerId,
    sellerName: 'Seller',
    sold: sold,
    buyerEmail: buyerEmail,
  );
}

/// Lets pending stream events and futures run.
Future<void> flush() => Future<void>.delayed(Duration.zero);
