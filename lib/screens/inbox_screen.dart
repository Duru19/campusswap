import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../widgets/state_views.dart';
import 'chat_screen.dart';

// SCREEN 12: MESSAGES (INBOX)

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChatProvider>();
    final myUid = context.watch<AuthProvider>().user?.uid ?? '';
    final chats = provider.chats;

    Widget body;
    if (provider.isLoading) {
      body = const LoadingView(message: 'Loading messages...');
    } else if (provider.error != null) {
      body = ErrorView(message: provider.error!, onRetry: provider.retry);
    } else if (chats.isEmpty) {
      body = const EmptyView(
        message: 'No messages yet.\nOpen a listing to message the seller.',
        icon: Icons.chat_bubble_outline,
      );
    } else {
      body = ListView.separated(
        itemCount: chats.length,
        separatorBuilder: (_, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final chat = chats[index];
          final selling = chat.sellerId == myUid;
          return ListTile(
            leading: CircleAvatar(
              child: Icon(selling ? Icons.sell_outlined : Icons.shopping_bag),
            ),
            title: Text(chat.otherName(myUid)),
            subtitle: Text(
              '${chat.listingTitle} · ${chat.lastMessage}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text(selling ? 'Selling' : 'Buying'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ChatScreen(chat: chat)),
              );
            },
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: body,
    );
  }
}
