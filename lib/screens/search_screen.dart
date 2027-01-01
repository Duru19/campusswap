import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/listing.dart';
import '../providers/listing_provider.dart';
import '../providers/search_history_provider.dart';
import '../widgets/listing_tile.dart';
import '../widgets/state_views.dart';

// SCREEN 4: SEARCH

enum SortOrder { newest, priceLow, priceHigh }

/// Filters and sorts listings. Kept outside the widget so it can be tested.
List<Listing> filterListings(
  List<Listing> source, {
  String query = '',
  String category = 'All',
  double? minPrice,
  double? maxPrice,
  SortOrder sort = SortOrder.newest,
}) {
  final text = query.trim().toLowerCase();
  final result = source.where((item) {
    if (text.isNotEmpty && !item.title.toLowerCase().contains(text)) {
      return false;
    }
    if (category != 'All' && item.category != category) return false;
    if (minPrice != null && item.price < minPrice) return false;
    if (maxPrice != null && item.price > maxPrice) return false;
    return true;
  }).toList();

  switch (sort) {
    case SortOrder.priceLow:
      result.sort((a, b) => a.price.compareTo(b.price));
    case SortOrder.priceHigh:
      result.sort((a, b) => b.price.compareTo(a.price));
    case SortOrder.newest:
      break; // the provider already gives newest first
  }
  return result;
}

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
  SortOrder sort = SortOrder.newest;
  bool filtered = false;

  @override
  void dispose() {
    query.dispose();
    minPrice.dispose();
    maxPrice.dispose();
    super.dispose();
  }

  void saveSearch() {
    final text = query.text.trim();
    if (text.isNotEmpty) context.read<SearchHistoryProvider>().add(text);
  }

  void useRecent(String text) {
    query.text = text;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ListingProvider>();
    final history = context.watch<SearchHistoryProvider>();

    final items = filterListings(
      provider.activeListings,
      query: query.text,
      category: filtered ? category : 'All',
      minPrice: filtered ? double.tryParse(minPrice.text) : null,
      maxPrice: filtered ? double.tryParse(maxPrice.text) : null,
      sort: sort,
    );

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
            onTap: () {
              saveSearch();
              widget.onTap(item);
            },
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
          onSubmitted: (_) => saveSearch(),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: 'Search items...',
            suffixIcon: query.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => useRecent(''),
                  ),
          ),
        ),
        // Recent searches, saved on the device for this user.
        if (query.text.isEmpty && history.items.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('Recent searches'),
              const Spacer(),
              TextButton(
                onPressed: history.clear,
                child: const Text('Clear'),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            children: history.items
                .map(
                  (text) => ActionChip(
                    avatar: const Icon(Icons.history, size: 16),
                    label: Text(text),
                    onPressed: () => useRecent(text),
                  ),
                )
                .toList(),
          ),
        ],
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
        DropdownButtonFormField<SortOrder>(
          initialValue: sort,
          decoration: const InputDecoration(labelText: 'Sort by'),
          items: const [
            DropdownMenuItem(value: SortOrder.newest, child: Text('Newest')),
            DropdownMenuItem(
              value: SortOrder.priceLow,
              child: Text('Price: low to high'),
            ),
            DropdownMenuItem(
              value: SortOrder.priceHigh,
              child: Text('Price: high to low'),
            ),
          ],
          onChanged: (value) =>
              setState(() => sort = value ?? SortOrder.newest),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () {
            saveSearch();
            setState(() => filtered = true);
          },
          child: const Text('Apply Filters'),
        ),
        const SizedBox(height: 12),
        ...results,
      ],
    );
  }
}
