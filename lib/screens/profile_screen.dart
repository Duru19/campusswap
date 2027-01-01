import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/listing.dart';
import '../providers/auth_provider.dart';
import '../providers/listing_provider.dart';
import '../providers/settings_provider.dart';
import '../services/firestore_write.dart';
import '../utils/ui_helpers.dart';
import '../widgets/state_views.dart';
import 'edit_profile_screen.dart';

// SCREEN 8: MY PROFILE

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onTap,
    required this.onEdit,
  });

  final void Function(Listing) onTap;
  final void Function(Listing) onEdit;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Local toggle: 0 = Active, 1 = Sold, 2 = Bought.
  int section = 0;

  Future<void> delete(Listing item) async {
    final provider = context.read<ListingProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete listing?'),
        content: Text('Remove ${item.title}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final synced = await provider.delete(item.id);
      messenger.showSnackBar(
        SnackBar(
          content: Text(synced ? '${item.title} deleted.' : offlineSavedMessage),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Could not delete the listing.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final provider = context.watch<ListingProvider>();
    final settings = context.watch<SettingsProvider>();

    if (user == null) return const SizedBox.shrink();

    final bought = section == 2;
    final items = bought
        ? provider.boughtBy(user.email)
        : provider.listingsOf(user.uid, sold: section == 1);

    Widget list;
    if (provider.isLoading) {
      list = const LoadingView(message: 'Loading your listings...');
    } else if (provider.error != null) {
      list = ErrorView(message: provider.error!, onRetry: provider.retry);
    } else if (items.isEmpty) {
      list = EmptyView(
        message: switch (section) {
          1 => 'You have not sold anything yet.',
          2 => 'You have not bought anything yet.',
          _ => 'You have no active listings. Tap Sell to add one.',
        },
      );
    } else {
      list = Column(
        children: items.map((item) {
          return Card(
            child: ListTile(
              leading: SizedBox(
                width: 55,
                child: listingImage(item, height: 55),
              ),
              title: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                bought
                    ? '${priceText(item.price)} · from ${item.sellerName}'
                    : priceText(item.price),
              ),
              onTap: () => widget.onTap(item),
              // Bought items belong to someone else: no edit or delete.
              trailing: bought
                  ? const Icon(Icons.chevron_right)
                  : PopupMenuButton<String>(
                onSelected: (action) {
                  if (action == 'Edit') {
                    widget.onEdit(item);
                  } else {
                    delete(item);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'Edit', child: Text('Edit')),
                  PopupMenuItem(value: 'Delete', child: Text('Delete')),
                ],
              ),
            ),
          );
        }).toList(),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CircleAvatar(
          radius: 38,
          child: Icon(Icons.person, size: 40),
        ),
        const SizedBox(height: 12),
        Text(
          user.name,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Text(user.email, textAlign: TextAlign.center),
        if (user.phone.isNotEmpty)
          Text(user.phone, textAlign: TextAlign.center),
        Center(
          child: TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EditProfileScreen()),
            ),
            icon: const Icon(Icons.edit, size: 18),
            label: const Text('Edit profile'),
          ),
        ),
        // Saved with Shared Preferences and restored on restart.
        SwitchListTile(
          title: const Text('Dark mode'),
          value: settings.darkMode,
          onChanged: settings.setDarkMode,
        ),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Active')),
            ButtonSegment(value: 1, label: Text('Sold')),
            ButtonSegment(value: 2, label: Text('Bought')),
          ],
          selected: {section},
          onSelectionChanged: (value) =>
              setState(() => section = value.first),
        ),
        const SizedBox(height: 12),
        list,
      ],
    );
  }
}
