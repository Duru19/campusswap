import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/listing.dart';
import '../providers/favorites_provider.dart';
import '../services/firestore_write.dart';
import '../utils/ui_helpers.dart';

/// Heart button that saves / removes a listing in the user's favorites.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.listingId, this.color});

  final String listingId;
  final Color? color;

  Future<void> _toggle(BuildContext context) async {
    try {
      final result =
          await context.read<FavoritesProvider>().toggle(listingId);
      // null = a change for this listing is still running (quick taps).
      if (result == null || !context.mounted) return;
      showSnack(
        context,
        !result.synced
            ? offlineSavedMessage
            : result.added
                ? 'Added to favorites.'
                : 'Removed from favorites.',
      );
    } catch (_) {
      if (!context.mounted) return;
      showSnack(context, 'Could not update favorites.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite =
        context.watch<FavoritesProvider>().isFavorite(listingId);
    return IconButton(
      onPressed: () => _toggle(context),
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: color ?? primary,
      ),
    );
  }
}

class ListingTile extends StatelessWidget {
  const ListingTile({
    super.key,
    required this.item,
    required this.onTap,
    this.compact = false,
  });

  final Listing item;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.all(5),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: compact ? _compact() : _large(),
        ),
      ),
    );
  }

  Widget _compact() {
    return Row(
      children: [
        SizedBox(width: 90, child: listingImage(item, height: 82)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(priceText(item.price)),
              Text(item.category),
              if (item.sold) const Text('SOLD'),
            ],
          ),
        ),
        FavoriteButton(listingId: item.id),
      ],
    );
  }

  Widget _large() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        listingImage(item),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            FavoriteButton(listingId: item.id),
          ],
        ),
        Text(
          priceText(item.price),
          style: const TextStyle(
            color: primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (item.sold) const Text('SOLD'),
      ],
    );
  }
}
