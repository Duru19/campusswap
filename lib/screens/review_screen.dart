import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/listing.dart';
import '../models/review.dart';
import '../providers/auth_provider.dart';
import '../providers/review_provider.dart';
import '../services/firestore_write.dart';

// SCREEN 11: LEAVE A REVIEW

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.listing});

  final Listing listing;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final formKey = GlobalKey<FormState>();
  final comment = TextEditingController();
  int rating = 5; // local UI state

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final provider = context.read<ReviewProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final review = Review(
      id: '',
      listingId: widget.listing.id,
      listingTitle: widget.listing.title,
      sellerId: widget.listing.sellerId,
      sellerName: widget.listing.sellerName,
      authorId: user.uid,
      authorName: user.name,
      rating: rating,
      comment: comment.text.trim(),
      createdAt: DateTime.now(),
    );

    try {
      final synced = await provider.submit(review);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            synced ? 'Your review was submitted.' : offlineSavedMessage,
          ),
        ),
      );
      navigator.pop();
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Could not submit the review. Try again.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final submitting = context.watch<ReviewProvider>().isSubmitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Leave a Review')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              widget.listing.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text('Seller: ${widget.listing.sellerName}'),
            const SizedBox(height: 20),
            const Text('How was the seller?'),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  onPressed: () => setState(() => rating = index + 1),
                  icon: Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    color: Colors.orange,
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: comment,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Comment'),
              validator: (v) => (v ?? '').trim().isEmpty
                  ? 'Please write a comment'
                  : null,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: submitting ? null : submit,
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
