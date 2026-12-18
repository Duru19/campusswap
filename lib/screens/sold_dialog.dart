import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/listing.dart';
import '../providers/listing_provider.dart';
import '../utils/ui_helpers.dart';

// SCREEN 7: MARK AS SOLD

class SoldDialog extends StatefulWidget {
  const SoldDialog({super.key, required this.item});

  final Listing item;

  @override
  State<SoldDialog> createState() => _SoldDialogState();
}

class _SoldDialogState extends State<SoldDialog> {
  final formKey = GlobalKey<FormState>();
  final buyer = TextEditingController();
  bool saving = false;

  @override
  void dispose() {
    buyer.dispose();
    super.dispose();
  }

  Future<void> confirm() async {
    if (!formKey.currentState!.validate()) return;

    final provider = context.read<ListingProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => saving = true);
    try {
      await provider.markSold(widget.item.id, buyer.text.trim());
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Listing marked as sold.')),
      );
    } catch (_) {
      if (mounted) setState(() => saving = false);
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Could not update the listing.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Who bought it?'),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Only this buyer can review you.'),
            const SizedBox(height: 12),
            TextFormField(
              controller: buyer,
              decoration: const InputDecoration(
                labelText: 'Buyer university email',
              ),
              validator: (v) => validEmail(v ?? '')
                  ? null
                  : 'Enter a valid university email',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: saving ? null : confirm,
          child: const Text('Confirm'),
        ),
      ],
    );
  }
}
