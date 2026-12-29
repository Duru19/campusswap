import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_write.dart';

/// Favorites are private to each user:
/// users/{uid}/favorites/{listingId}
class FavoriteService {
  FavoriteService({FirebaseFirestore? db})
      : _dbOverride = db;

  // Created lazily so tests can use a fake service without Firebase.
  final FirebaseFirestore? _dbOverride;
  FirebaseFirestore get _db => _dbOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _favorites(String uid) =>
      _db.collection('users').doc(uid).collection('favorites');

  Stream<Set<String>> watchFavoriteIds(String uid) {
    return _favorites(uid)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());
  }

  /// Returns false if the change was saved offline and will sync later.
  Future<bool> add(String uid, String listingId) {
    return waitForServer(_favorites(uid).doc(listingId).set({
      'listingId': listingId,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    }));
  }

  Future<bool> remove(String uid, String listingId) {
    return waitForServer(_favorites(uid).doc(listingId).delete());
  }
}
