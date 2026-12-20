import 'package:cloud_firestore/cloud_firestore.dart';

/// Favorites are private to each user:
/// users/{uid}/favorites/{listingId}
class FavoriteService {
  FavoriteService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _favorites(String uid) =>
      _db.collection('users').doc(uid).collection('favorites');

  Stream<Set<String>> watchFavoriteIds(String uid) {
    return _favorites(uid)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());
  }

  Future<void> add(String uid, String listingId) async {
    await _favorites(uid).doc(listingId).set({
      'listingId': listingId,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> remove(String uid, String listingId) async {
    await _favorites(uid).doc(listingId).delete();
  }
}
