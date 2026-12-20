import 'json_helpers.dart';

/// A buyer's review of a seller after a sale.
/// Stored in the Firestore collection `reviews`.
class Review {
  const Review({
    required this.id,
    required this.listingId,
    required this.listingTitle,
    required this.sellerId,
    required this.sellerName,
    required this.authorId,
    required this.authorName,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  final String id;
  final String listingId;
  final String listingTitle;
  final String sellerId;
  final String sellerName;
  final String authorId;
  final String authorName;
  final int rating; // 1 to 5
  final String comment;
  final DateTime? createdAt;

  factory Review.fromMap(Map<String, dynamic>? map, String id) {
    final data = map ?? const <String, dynamic>{};
    return Review(
      id: id,
      listingId: readString(data['listingId']),
      listingTitle: readString(data['listingTitle']),
      sellerId: readString(data['sellerId']),
      sellerName: readString(data['sellerName']),
      authorId: readString(data['authorId']),
      authorName: readString(data['authorName'], 'Anonymous'),
      rating: readInt(data['rating'], 5).clamp(1, 5).toInt(),
      comment: readString(data['comment']),
      createdAt: readDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'listingId': listingId,
      'listingTitle': listingTitle,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'authorId': authorId,
      'authorName': authorName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt?.millisecondsSinceEpoch,
    };
  }
}
