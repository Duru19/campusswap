import 'json_helpers.dart';

/// One message in a chat. If [offerPrice] is set, the message is a price
/// offer that the seller can accept or reject.
/// Stored in `chats/{chatId}/messages/{id}`.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    this.offerPrice,
    this.offerStatus = '',
    this.createdAt,
  });

  static const pending = 'pending';
  static const accepted = 'accepted';
  static const rejected = 'rejected';

  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final double? offerPrice;
  final String offerStatus; // '', pending, accepted, rejected
  final DateTime? createdAt;

  bool get isOffer => offerPrice != null;

  factory ChatMessage.fromMap(Map<String, dynamic>? map, String id) {
    final data = map ?? const <String, dynamic>{};
    final rawOffer = data['offerPrice'];
    return ChatMessage(
      id: id,
      senderId: readString(data['senderId']),
      senderName: readString(data['senderName'], 'User'),
      text: readString(data['text']),
      offerPrice: rawOffer == null ? null : readDouble(rawOffer),
      offerStatus: readString(data['offerStatus']),
      createdAt: readDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'offerPrice': offerPrice,
      'offerStatus': offerStatus,
      'createdAt': createdAt?.millisecondsSinceEpoch,
    };
  }
}
