import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/listing_provider.dart';

/// Shown at the top of the app when the listings come from the device
/// cache, so the user knows the data may be out of date.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  static String timeText(DateTime? time) {
    if (time == null) return 'not loaded yet';
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    final clock = '${two(time.hour)}:${two(time.minute)}';
    final sameDay = time.year == now.year &&
        time.month == now.month &&
        time.day == now.day;
    return sameDay ? 'today $clock' : '${two(time.day)}.${two(time.month)} $clock';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ListingProvider>();
    if (!provider.isOffline || provider.isLoading) {
      return const SizedBox.shrink();
    }

    return Material(
      color: Colors.orange.shade700,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              const Icon(Icons.cloud_off, size: 18, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Offline: showing saved data '
                  '(last updated ${timeText(provider.lastSynced)})',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
