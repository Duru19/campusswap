import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/listing.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/offline_banner.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'inbox_screen.dart';
import 'listing_form_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

// MAIN NAVIGATION

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;

  @override
  void initState() {
    super.initState();
    _restoreTab();
  }

  /// Opens the tab the user had open last time (saved per user).
  Future<void> _restoreTab() async {
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return;
    final saved = await context.read<SettingsProvider>().lastTab(uid);
    if (mounted && saved != tab) setState(() => tab = saved);
  }

  void selectTab(int value) {
    setState(() => tab = value);
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid != null) context.read<SettingsProvider>().saveLastTab(uid, value);
  }

  void openDetails(Listing item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(listingId: item.id),
      ),
    );
  }

  void editListing(Listing item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ListingFormScreen(
          existing: item,
          onComplete: () => Navigator.pop(context),
        ),
      ),
    );
  }

  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    // Remove every pushed screen so the user cannot go back to them.
    Navigator.of(context).popUntil((route) => route.isFirst);
    await context.read<AuthProvider>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        onTap: openDetails,
        onSearch: () => selectTab(1),
      ),
      SearchScreen(onTap: openDetails),
      ListingFormScreen(
        embedded: true,
        onComplete: () => selectTab(0),
      ),
      FavoritesScreen(onTap: openDetails),
      ProfileScreen(onTap: openDetails, onEdit: editListing),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          const [
            'CampusSwap',
            'Search',
            'New Listing',
            'Favorites',
            'Profile',
          ][tab],
        ),
        actions: [
          IconButton(
            tooltip: 'Messages',
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InboxScreen()),
            ),
          ),
          if (tab == 4)
            TextButton(
              onPressed: logout,
              child: const Text('Log out'),
            ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(child: IndexedStack(index: tab, children: screens)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            label: 'Sell',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
