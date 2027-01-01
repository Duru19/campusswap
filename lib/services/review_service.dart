import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/review.dart';
import 'firestore_write.dart';

class ReviewService {
  ReviewService({FirebaseFirestore? db})
      : _dbOverride = db;

  // Created lazily so tests can use a fake service without Firebase.
  final FirebaseFirestore? _dbOverride;
  FirebaseFirestore get _db => _dbOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _reviews =>
      _db.collection('reviews');

  /// Live reviews for one seller, newest first.
  Stream<List<Review>> watchSellerReviews(String sellerId) {
    return _reviews
        .where('sellerId', isEqualTo: sellerId)
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs
          .map((doc) => Review.fromMap(doc.data(), doc.id))
          .toList();
      items.sort((a, b) {
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bTime.compareTo(aTime);
      });
      return items;
    });
  }

  /// One review per buyer per listing: the document id is
  /// `listingId_authorId`, so submitting again updates it.
  /// Returns false if the review was saved offline and will sync later.
  Future<bool> submit(Review review) {
    final id = '${review.listingId}_${review.authorId}';
    return waitForServer(_reviews.doc(id).set(review.toMap()));
  }
}
