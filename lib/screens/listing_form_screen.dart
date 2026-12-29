import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/listing.dart';
import '../providers/auth_provider.dart';
import '../providers/listing_provider.dart';
import '../services/firestore_write.dart';
import '../utils/ui_helpers.dart';

// SCREEN 6: CREATE / EDIT LISTING

class ListingFormScreen extends StatefulWidget {
  const ListingFormScreen({
    super.key,
    required this.onComplete,
    this.existing,
    this.embedded = false,
  });

  final VoidCallback onComplete;
  final Listing? existing;
  final bool embedded;

  @override
  State<ListingFormScreen> createState() => _ListingFormScreenState();
}

class _ListingFormScreenState extends State<ListingFormScreen> {
  final formKey = GlobalKey<FormState>();

  late final title = TextEditingController(text: widget.existing?.title);
  late final description =
      TextEditingController(text: widget.existing?.description);
  late final price = TextEditingController(
    text: widget.existing?.price.toStringAsFixed(0),
  );
  late final image = TextEditingController(text: widget.existing?.imageUrl);

  // Unknown values (e.g. a record added in the console) fall back to
  // a valid dropdown option.
  late String category = categories.contains(widget.existing?.category)
      ? widget.existing!.category
      : 'Books';
  late String condition = conditions.contains(widget.existing?.condition)
      ? widget.existing!.condition
      : 'Good';

  bool saving = false;
  int formVersion = 0; // changes to rebuild the dropdowns after reset

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    price.dispose();
    image.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (saving) return; // ignore repeated quick taps
    if (!formKey.currentState!.validate()) return;

    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final provider = context.read<ListingProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final isNew = widget.existing == null;

    final base = widget.existing ??
        Listing(
          id: '',
          title: '',
          price: 0,
          category: category,
          condition: condition,
          description: '',
          sellerId: user.uid,
          sellerName: user.name,
          sellerEmail: user.email,
        );

    final item = base.copyWith(
      title: title.text.trim(),
      description: description.text.trim(),
      price: double.parse(price.text.replaceAll(',', '.')),
      category: category,
      condition: condition,
      imageUrl: image.text.trim(),
    );

    setState(() => saving = true);
    try {
      final synced =
          isNew ? await provider.create(item) : await provider.update(item);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            !synced
                ? offlineSavedMessage
                : isNew
                    ? 'Listing posted successfully.'
                    : 'Listing updated.',
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Could not save the listing. Try again.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      if (mounted) setState(() => saving = false);
      return;
    }

    if (!mounted) return;
    setState(() => saving = false);

    if (widget.embedded) {
      title.clear();
      description.clear();
      price.clear();
      image.clear();
      setState(() {
        category = 'Books';
        condition = 'Good';
        formVersion++;
      });
    }

    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              title: Text(
                widget.existing == null ? 'New Listing' : 'Edit Listing',
              ),
            ),
      body: SafeArea(
        child: Form(
          key: formKey,
          child: ListView(
            key: ValueKey(formVersion),
            padding: const EdgeInsets.all(18),
            children: [
              Image.asset('assets/placeholder.png', height: 130),
              const SizedBox(height: 12),
              TextFormField(
                controller: image,
                decoration: const InputDecoration(
                  labelText: 'Photo URL (optional)',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: title,
                maxLength: 60,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: description,
                minLines: 2,
                maxLines: 4,
                maxLength: 500,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? 'Description is required'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: price,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Price (0 for free)',
                ),
                validator: (v) {
                  final number =
                      double.tryParse((v ?? '').replaceAll(',', '.'));
                  if (number == null || !number.isFinite || number < 0) {
                    return 'Enter a valid price';
                  }
                  if (number > 1000000) {
                    return 'Price is too high';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: categories
                    .map((value) => DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        ))
                    .toList(),
                onChanged: (value) => category = value ?? 'Books',
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: condition,
                decoration: const InputDecoration(labelText: 'Condition'),
                items: conditions
                    .map((value) => DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        ))
                    .toList(),
                onChanged: (value) => condition = value ?? 'Good',
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: saving ? null : submit,
                child: saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        widget.existing == null
                            ? 'Post Listing'
                            : 'Save Changes',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
