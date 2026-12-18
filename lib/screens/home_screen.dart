import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/listing.dart';
import '../providers/listing_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/listing_tile.dart';
import '../widgets/state_views.dart';

// SCREEN 3: HOME

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onTap,
    required this.onSearch,
  });

  final void Function(Listing) onTap;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ListingProvider>();
    final settings = context.watch<SettingsProvider>();
    // The selected category is saved with Shared Preferences.
    final category = settings.homeCategory;

    final items = provider.activeListings
        .where((item) => category == 'All' || item.category == category)
        .toList();

    Widget content;
    if (provider.isLoading) {
      content = const LoadingView(message: 'Loading listings...');
    } else if (provider.error != null) {
      content = ErrorView(
        message: provider.error!,
        onRetry: provider.retry,
      );
    } else if (items.isEmpty) {
      content = EmptyView(
        message: category == 'All'
            ? 'No listings yet. Be the first to sell something!'
            : 'No listings in $category yet.',
      );
    } else {
      content = LayoutBuilder(
        builder: (context, constraints) {
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: constraints.maxWidth > 550 ? 3 : 2,
              mainAxisExtent: 255,
            ),
            itemBuilder: (context, index) {
              return ListingTile(
                item: items[index],
                onTap: () => onTap(items[index]),
              );
            },
          );
        },
      );
    }

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        TextField(
          readOnly: true,
          onTap: onSearch,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search items...',
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['All', 'Books', 'Electronics', 'Furniture', 'Clothing']
                .map((value) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(value),
                  selected: category == value,
                  onSelected: (_) => settings.setHomeCategory(value),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Newest listings',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        content,
      ],
    );
  }
}
