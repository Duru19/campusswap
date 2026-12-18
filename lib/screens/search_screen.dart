import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/listing.dart';
import '../providers/listing_provider.dart';
import '../widgets/listing_tile.dart';
import '../widgets/state_views.dart';

// SCREEN 4: SEARCH

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.onTap});

  final void Function(Listing) onTap;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final query = TextEditingController();
  final minPrice = TextEditingController();
  final maxPrice = TextEditingController();

  // Local filter state for this screen only.
  String category = 'All';
  bool filtered = false;

  @override
  void dispose() {
    query.dispose();
    minPrice.dispose();
    maxPrice.dispose();
    super.dispose();
  }

  List<Listing> _filter(List<Listing> source) {
    return source.where((item) {
      if (!item.title.toLowerCase().contains(query.text.toLowerCase())) {
        return false;
      }
      if (!filtered) return true;

      final minimum = double.tryParse(minPrice.text) ?? 0;
      final maximum = double.tryParse(maxPrice.text) ?? double.infinity;

      return (category == 'All' || item.category == category) &&
          item.price >= minimum &&
          item.price <= maximum;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ListingProvider>();
    final items = _filter(provider.activeListings);

    List<Widget> results;
    if (provider.isLoading) {
      results = [const LoadingView()];
    } else if (provider.error != null) {
      results = [
        ErrorView(message: provider.error!, onRetry: provider.retry),
      ];
    } else if (items.isEmpty) {
      results = [
        const EmptyView(
          message: 'No items match your search.',
          icon: Icons.search_off,
        ),
      ];
    } else {
      results = [
        Text('${items.length} results'),
        ...items.map(
          (item) => ListingTile(
            item: item,
            compact: true,
            onTap: () => widget.onTap(item),
          ),
        ),
      ];
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: query,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search items...',
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: category,
          decoration: const InputDecoration(labelText: 'Category'),
          items: ['All', 'Books', 'Electronics', 'Furniture', 'Clothing']
              .map((value) => DropdownMenuItem(
                    value: value,
                    child: Text(value),
                  ))
              .toList(),
          onChanged: (value) => setState(() => category = value ?? 'All'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: minPrice,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Min price'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: maxPrice,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Max price'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => setState(() => filtered = true),
          child: const Text('Apply Filters'),
        ),
        const SizedBox(height: 12),
        ...results,
      ],
    );
  }
}
