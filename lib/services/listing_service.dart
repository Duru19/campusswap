import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/listing.dart';
import 'firestore_write.dart';

/// One update of the listings stream.
class ListingsSnapshot {
  const ListingsSnapshot(this.items, {this.fromCache = false});

  final List<Listing> items;

  /// True when the data comes from the device cache (no connection).
  final bool fromCache;
}

/// Create, read, update and delete for listings in Firestore.
/// Firestore's offline persistence keeps a copy of the listings on the
/// device, so the last loaded list is still shown without a connection.
class ListingService {
  ListingService({FirebaseFirestore? db})
      : _dbOverride = db;

  // Created lazily so tests can use a fake service without Firebase.
  final FirebaseFirestore? _dbOverride;
  FirebaseFirestore get _db => _dbOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _listings =>
      _db.collection('listings');

  /// Live list of all listings, newest first, with a flag that says
  /// whether the data came from the cache.
  Stream<ListingsSnapshot> watchListings() {
    return _listings
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
      final items = snapshot.docs
          .map((doc) => Listing.fromMap(doc.data(), doc.id))
          .toList();
      // Sorted here (not with orderBy) so documents without a
      // createdAt field are still shown.
      items.sort((a, b) {
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bTime.compareTo(aTime);
      });
      return ListingsSnapshot(
        items,
        fromCache: snapshot.metadata.isFromCache,
      );
    });
  }

  // Each write returns true if the server confirmed it and false if it was
  // saved on the device and will be sent when the connection is back.

  Future<bool> create(Listing listing) {
    return waitForServer(_listings.doc().set(listing.toMap()));
  }

  Future<bool> update(Listing listing) {
    return waitForServer(_listings.doc(listing.id).update(listing.toMap()));
  }

  Future<bool> delete(String id) {
    return waitForServer(_listings.doc(id).delete());
  }

  Future<bool> markSold(String id, String buyerEmail) {
    return waitForServer(_listings.doc(id).update({
      'sold': true,
      'buyerEmail': buyerEmail.trim().toLowerCase(),
    }));
  }
}
