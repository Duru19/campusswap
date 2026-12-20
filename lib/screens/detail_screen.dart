import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/listing.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/listing_provider.dart';
import '../utils/ui_helpers.dart';
import '../widgets/listing_tile.dart';
import '../widgets/state_views.dart';
import 'chat_screen.dart';
import 'listing_form_screen.dart';
import 'review_screen.dart';
import 'seller_screen.dart';
import 'sold_dialog.dart';

// SCREEN 5: LISTING DETAILS

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.listingId});

  /// Only the id is passed; the latest version is read from the
  /// provider so edits and "sold" updates show up immediately.
  final String listingId;

  Future<void> _openChat(
    BuildContext context,
    Listing listing, {
    required bool offer,
  }) async {
    final provider = context.read<ChatProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final chat = await provider.openChatFor(listing);
      navigator.push(
        MaterialPageRoute(
          builder: (_) => ChatScreen(chat: chat, openOfferDialog: offer),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Could not open the chat. Try again.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ListingProvider>();
    final user = context.watch<AuthProvider>().user;
    final listing = provider.byId(listingId);

    if (listing == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Listing Details')),
        body: provider.isLoading
            ? const LoadingView()
            : const EmptyView(
                message: 'This listing is no longer available.',
              ),
      );
    }

    final isOwner = user != null && listing.sellerId == user.uid;
    final isBuyer = user != null &&
        listing.sold &&
        listing.buyerEmail.toLowerCase() == user.email.toLowerCase();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listing Details'),
        actions: [FavoriteButton(listingId: listing.id, color: primary)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          listingImage(listing, height: 230),
          const SizedBox(height: 16),
          Text(
            listing.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            priceText(listing.price),
            style: const TextStyle(
              fontSize: 21,
              color: primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Text(listing.category)),
              Chip(label: Text(listing.condition)),
              if (listing.sold) const Chip(label: Text('Sold')),
            ],
          ),
          const SizedBox(height: 12),
          Text(listing.description),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(listing.sellerName),
              subtitle: Text(
                listing.sellerEmail.isEmpty
                    ? 'Seller profile and reviews'
                    : listing.sellerEmail,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SellerScreen(
                      sellerId: listing.sellerId,
                      sellerName: listing.sellerName,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          if (isOwner) ...[
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ListingFormScreen(
                      existing: listing,
                      onComplete: () => Navigator.pop(context),
                    ),
                  ),
                );
              },
              child: const Text('Edit'),
            ),
            FilledButton(
              onPressed: listing.sold
                  ? null
                  : () {
                      showDialog<void>(
                        context: context,
                        builder: (_) => SoldDialog(item: listing),
                      );
                    },
              child: const Text('Mark as Sold'),
            ),
          ] else if (isBuyer)
            FilledButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReviewScreen(listing: listing),
                  ),
                );
              },
              child: const Text('Leave a Review'),
            )
          else if (!listing.sold) ...[
            OutlinedButton.icon(
              onPressed: () => _openChat(context, listing, offer: false),
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Message seller'),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _openChat(context, listing, offer: true),
              icon: const Icon(Icons.local_offer_outlined),
              label: const Text('Make an offer'),
            ),
          ],
        ],
      ),
    );
  }
}
