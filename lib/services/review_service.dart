import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/review.dart';

class ReviewService {
  ReviewService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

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
  Future<void> submit(Review review) async {
    final id = '${review.listingId}_${review.authorId}';
    await _reviews.doc(id).set(review.toMap());
  }
}
