import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/listing.dart';
import '../providers/favorites_provider.dart';
import '../providers/listing_provider.dart';
import '../widgets/listing_tile.dart';
import '../widgets/state_views.dart';

// SCREEN 10: FAVORITES

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.onTap});

  final void Function(Listing) onTap;

  @override
  Widget build(BuildContext context) {
    final listings = context.watch<ListingProvider>();
    final favorites = context.watch<FavoritesProvider>();

    if (listings.isLoading || favorites.isLoading) {
      return const LoadingView(message: 'Loading favorites...');
    }

    final error = favorites.error ?? listings.error;
    if (error != null) {
      return ErrorView(
        message: error,
        onRetry: () {
          favorites.retry();
          listings.retry();
        },
      );
    }

    final items = listings.listings
        .where((item) => favorites.isFavorite(item.id))
        .toList();

    if (items.isEmpty) {
      return const EmptyView(
        message: 'No favorites yet. Tap a heart to save an item.',
        icon: Icons.favorite_border,
      );
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: items
          .map((item) => ListingTile(
                item: item,
                compact: true,
                onTap: () => onTap(item),
              ))
          .toList(),
    );
  }
}
