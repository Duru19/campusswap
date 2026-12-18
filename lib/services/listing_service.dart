import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/listing.dart';

/// Create, read, update and delete for listings in Firestore.
class ListingService {
  ListingService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _listings =>
      _db.collection('listings');

  /// Live list of all listings, newest first.
  Stream<List<Listing>> watchListings() {
    return _listings.snapshots().map((snapshot) {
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
      return items;
    });
  }

  Future<void> create(Listing listing) async {
    await _listings.add(listing.toMap());
  }

  Future<void> update(Listing listing) async {
    await _listings.doc(listing.id).update(listing.toMap());
  }

  Future<void> delete(String id) async {
    await _listings.doc(id).delete();
  }

  Future<void> markSold(String id, String buyerEmail) async {
    await _listings.doc(id).update({
      'sold': true,
      'buyerEmail': buyerEmail.trim().toLowerCase(),
    });
  }
}
