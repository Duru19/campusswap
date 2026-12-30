import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat.dart';
import '../models/chat_message.dart';
import 'firestore_write.dart';

/// Chats between buyers and sellers, with price offers.
class ChatService {
  ChatService({FirebaseFirestore? db})
      : _dbOverride = db;

  // Created lazily so tests can use a fake service without Firebase.
  final FirebaseFirestore? _dbOverride;
  FirebaseFirestore get _db => _dbOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _chats =>
      _db.collection('chats');

  CollectionReference<Map<String, dynamic>> _messages(String chatId) =>
      _chats.doc(chatId).collection('messages');

  /// One chat per listing and buyer.
  static String chatIdFor(String listingId, String buyerId) =>
      '${listingId}_$buyerId';

  /// Creates the chat if it does not exist yet (merge keeps old fields).
  Future<bool> openChat(Chat chat) {
    return waitForServer(
      _chats.doc(chat.id).set(chat.toMap(), SetOptions(merge: true)),
    );
  }

  /// All chats the user is part of, newest first.
  Stream<List<Chat>> watchChats(String uid) {
    return _chats
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs
          .map((doc) => Chat.fromMap(doc.data(), doc.id))
          .toList();
      items.sort((a, b) {
        final aTime = a.updatedAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.updatedAt?.millisecondsSinceEpoch ?? 0;
        return bTime.compareTo(aTime);
      });
      return items;
    });
  }

  Stream<List<ChatMessage>> watchMessages(String chatId) {
    return _messages(chatId)
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatMessage.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Saves the message and updates the chat preview in one batch.
  /// Returns false if the message was saved offline and will sync later.
  Future<bool> send(String chatId, ChatMessage message, String preview) {
    final batch = _db.batch();
    batch.set(_messages(chatId).doc(), message.toMap());
    batch.update(_chats.doc(chatId), {
      'lastMessage': preview,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
    return waitForServer(batch.commit());
  }

  Future<bool> setOfferStatus(
    String chatId,
    String messageId,
    String status,
    String preview,
  ) {
    final batch = _db.batch();
    batch.update(_messages(chatId).doc(messageId), {'offerStatus': status});
    batch.update(_chats.doc(chatId), {
      'lastMessage': preview,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
    return waitForServer(batch.commit());
  }
}
