import 'json_helpers.dart';

/// A conversation between a buyer and the seller about one listing.
/// Stored in `chats/{listingId_buyerId}`.
class Chat {
  const Chat({
    required this.id,
    required this.listingId,
    required this.listingTitle,
    required this.sellerId,
    required this.sellerName,
    required this.buyerId,
    required this.buyerName,
    this.lastMessage = '',
    this.updatedAt,
  });

  final String id;
  final String listingId;
  final String listingTitle;
  final String sellerId;
  final String sellerName;
  final String buyerId;
  final String buyerName;
  final String lastMessage;
  final DateTime? updatedAt;

  List<String> get participants => [sellerId, buyerId];

  /// Name of the other person in the chat.
  String otherName(String myUid) => myUid == sellerId ? buyerName : sellerName;

  factory Chat.fromMap(Map<String, dynamic>? map, String id) {
    final data = map ?? const <String, dynamic>{};
    return Chat(
      id: id,
      listingId: readString(data['listingId']),
      listingTitle: readString(data['listingTitle'], 'Listing'),
      sellerId: readString(data['sellerId']),
      sellerName: readString(data['sellerName'], 'Seller'),
      buyerId: readString(data['buyerId']),
      buyerName: readString(data['buyerName'], 'Buyer'),
      lastMessage: readString(data['lastMessage']),
      updatedAt: readDate(data['updatedAt']),
    );
  }

  /// Fields that describe the chat. lastMessage / updatedAt are written
  /// separately when a message is sent.
  Map<String, dynamic> toMap() {
    return {
      'listingId': listingId,
      'listingTitle': listingTitle,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'buyerId': buyerId,
      'buyerName': buyerName,
      'participants': participants,
    };
  }
}
