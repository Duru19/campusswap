import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/chat.dart';
import '../models/chat_message.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../services/firestore_write.dart';
import '../utils/ui_helpers.dart';
import '../widgets/state_views.dart';
import 'detail_screen.dart';

// SCREEN 13: CHAT WITH OFFERS

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.chat,
    this.openOfferDialog = false,
  });

  final Chat chat;

  /// True when opened from the "Make an offer" button.
  final bool openOfferDialog;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  late Stream<List<ChatMessage>> messages;
  bool sending = false;
  final Set<String> responding = {};

  @override
  void initState() {
    super.initState();
    _subscribe();
    if (widget.openOfferDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _makeOffer());
    }
  }

  void _subscribe() {
    messages = context.read<ChatProvider>().watchMessages(widget.chat.id);
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> _sendText() async {
    // The keyboard's send key also calls this, so check the flag here too:
    // quick repeated presses must not send the same message twice.
    if (sending) return;
    final text = input.text.trim();
    if (text.isEmpty) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => sending = true);
    try {
      input.clear();
      final synced =
          await context.read<ChatProvider>().sendText(widget.chat.id, text);
      if (!synced) {
        messenger.showSnackBar(
          const SnackBar(content: Text(offlineSavedMessage)),
        );
      }
    } catch (_) {
      input.text = text; // give the text back so it can be sent again
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Message could not be sent.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> _makeOffer() async {
    final provider = context.read<ChatProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final result = await showDialog<(double, String)>(
      context: context,
      builder: (_) => const _OfferDialog(),
    );
    if (result == null) return;

    try {
      final synced =
          await provider.sendOffer(widget.chat.id, result.$1, result.$2);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            synced
                ? 'Offer of ${priceText(result.$1)} sent.'
                : offlineSavedMessage,
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Offer could not be sent.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _respond(ChatMessage offer, bool accept) async {
    // Ignore a second tap on Accept / Reject while the first is saving.
    if (responding.contains(offer.id)) return;
    responding.add(offer.id);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final synced = await context
          .read<ChatProvider>()
          .respondToOffer(widget.chat.id, offer, accept: accept);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            !synced
                ? offlineSavedMessage
                : accept
                    ? 'Offer accepted. You can now mark the item as sold.'
                    : 'Offer rejected.',
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Could not update the offer.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      responding.remove(offer.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AuthProvider>().user;
    final myUid = me?.uid ?? '';
    final isSeller = myUid == widget.chat.sellerId;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // One line each, so long names or titles cannot overflow.
            Text(
              widget.chat.otherName(myUid),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              widget.chat.listingTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'View listing',
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    DetailScreen(listingId: widget.chat.listingId),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: messages,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return ErrorView(
                    message: 'Could not load messages.',
                    onRetry: () => setState(_subscribe),
                  );
                }
                if (!snapshot.hasData) {
                  return const LoadingView(message: 'Loading messages...');
                }
                final items = snapshot.data!;
                if (items.isEmpty) {
                  return EmptyView(
                    message: isSeller
                        ? 'No messages yet.'
                        : 'Say hi or make an offer for this item.',
                    icon: Icons.chat_bubble_outline,
                  );
                }
                // reverse: true keeps the newest message at the bottom.
                final reversed = items.reversed.toList();
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: reversed.length,
                  itemBuilder: (context, index) {
                    final message = reversed[index];
                    return _MessageBubble(
                      message: message,
                      mine: message.senderId == myUid,
                      canRespond: isSeller &&
                          message.isOffer &&
                          message.offerStatus == ChatMessage.pending &&
                          message.senderId != myUid,
                      onRespond: (accept) => _respond(message, accept),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
              child: Row(
                children: [
                  if (!isSeller)
                    IconButton(
                      tooltip: 'Make an offer',
                      onPressed: _makeOffer,
                      icon: const Icon(Icons.local_offer_outlined),
                    ),
                  Expanded(
                    child: TextField(
                      controller: input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendText(),
                      decoration: const InputDecoration(
                        hintText: 'Write a message...',
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: sending ? null : _sendText,
                    icon: const Icon(Icons.send, color: primary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.mine,
    required this.canRespond,
    required this.onRespond,
  });

  final ChatMessage message;
  final bool mine;
  final bool canRespond;
  final void Function(bool accept) onRespond;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background =
        mine ? scheme.primaryContainer : scheme.surfaceContainerHighest;

    Widget content;
    if (message.isOffer) {
      final status = message.offerStatus;
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_offer, size: 18),
              const SizedBox(width: 6),
              Text(
                'Offer: ${priceText(message.offerPrice ?? 0)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          if (message.text.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(message.text),
          ],
          const SizedBox(height: 4),
          Text(
            status == ChatMessage.accepted
                ? 'Accepted ✓'
                : status == ChatMessage.rejected
                    ? 'Rejected'
                    : 'Waiting for the seller',
            style: TextStyle(
              fontSize: 12,
              color: status == ChatMessage.accepted
                  ? Colors.green.shade700
                  : status == ChatMessage.rejected
                      ? Colors.red.shade700
                      : null,
            ),
          ),
          if (canRespond)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () => onRespond(false),
                  child: const Text('Reject'),
                ),
                FilledButton(
                  onPressed: () => onRespond(true),
                  child: const Text('Accept'),
                ),
              ],
            ),
        ],
      );
    } else {
      content = Text(message.text);
    }

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: content,
      ),
    );
  }
}

/// Asks for the offered price and an optional note.
class _OfferDialog extends StatefulWidget {
  const _OfferDialog();

  @override
  State<_OfferDialog> createState() => _OfferDialogState();
}

class _OfferDialogState extends State<_OfferDialog> {
  final formKey = GlobalKey<FormState>();
  final price = TextEditingController();
  final note = TextEditingController();

  @override
  void dispose() {
    price.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Make an offer'),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: price,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Your offer (TL)',
              ),
              validator: (v) {
                final number =
                    double.tryParse((v ?? '').replaceAll(',', '.'));
                if (number == null || !number.isFinite || number <= 0) {
                  return 'Enter a valid price';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: note,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.pop(context, (
              double.parse(price.text.replaceAll(',', '.')),
              note.text.trim(),
            ));
          },
          child: const Text('Send offer'),
        ),
      ],
    );
  }
}
