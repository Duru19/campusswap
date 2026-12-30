import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/chat.dart';
import '../models/chat_message.dart';
import '../models/listing.dart';
import '../services/chat_service.dart';
import '../utils/ui_helpers.dart';

/// The signed-in user's chats and the actions inside a chat.
class ChatProvider extends ChangeNotifier {
  ChatProvider(this._service);

  final ChatService _service;
  StreamSubscription<List<Chat>>? _sub;

  AppUser? _user;
  List<Chat> _chats = [];
  bool _loading = false;
  String? _error;

  bool get isLoading => _loading;
  String? get error => _error;

  /// Chats that have at least one message.
  List<Chat> get chats =>
      _chats.where((chat) => chat.lastMessage.isNotEmpty).toList();

  /// Called by ChangeNotifierProxyProvider; must not notify.
  void updateUser(AppUser? user) {
    if (user?.uid == _user?.uid) {
      _user = user;
      return;
    }
    _user = user;
    _sub?.cancel();
    _sub = null;
    _chats = [];
    _error = null;
    _loading = user != null;
    if (user != null) _listen(user.uid);
  }

  void _listen(String uid) {
    _sub = _service.watchChats(uid).listen(
      (items) {
        _chats = items;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _loading = false;
        _error = 'Could not load messages.';
        notifyListeners();
      },
    );
  }

  void retry() {
    final user = _user;
    if (user == null) return;
    _sub?.cancel();
    _loading = true;
    _error = null;
    notifyListeners();
    _listen(user.uid);
  }

  /// Opens (or creates) the chat between the current user and the
  /// seller of [listing].
  Future<Chat> openChatFor(Listing listing) async {
    final user = _user!;
    final chat = Chat(
      id: ChatService.chatIdFor(listing.id, user.uid),
      listingId: listing.id,
      listingTitle: listing.title,
      sellerId: listing.sellerId,
      sellerName: listing.sellerName,
      buyerId: user.uid,
      buyerName: user.name,
    );
    await _service.openChat(chat);
    return chat;
  }

  Stream<List<ChatMessage>> watchMessages(String chatId) =>
      _service.watchMessages(chatId);

  /// Returns false if the message was saved offline and will sync later.
  Future<bool> sendText(String chatId, String text) {
    final user = _user!;
    final message = ChatMessage(
      id: '',
      senderId: user.uid,
      senderName: user.name,
      text: text,
      createdAt: DateTime.now(),
    );
    return _service.send(chatId, message, text);
  }

  Future<bool> sendOffer(String chatId, double price, String note) {
    final user = _user!;
    final message = ChatMessage(
      id: '',
      senderId: user.uid,
      senderName: user.name,
      text: note,
      offerPrice: price,
      offerStatus: ChatMessage.pending,
      createdAt: DateTime.now(),
    );
    return _service.send(chatId, message, 'Offer: ${priceText(price)}');
  }

  Future<bool> respondToOffer(
    String chatId,
    ChatMessage offer, {
    required bool accept,
  }) {
    final status = accept ? ChatMessage.accepted : ChatMessage.rejected;
    final price = priceText(offer.offerPrice ?? 0);
    return _service.setOfferStatus(
      chatId,
      offer.id,
      status,
      accept ? 'Offer accepted: $price' : 'Offer rejected: $price',
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
