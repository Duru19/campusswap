import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/review.dart';
import '../providers/review_provider.dart';
import '../widgets/state_views.dart';

// SCREEN 9: SELLER PROFILE

class SellerScreen extends StatefulWidget {
  const SellerScreen({
    super.key,
    required this.sellerId,
    required this.sellerName,
  });

  final String sellerId;
  final String sellerName;

  @override
  State<SellerScreen> createState() => _SellerScreenState();
}

class _SellerScreenState extends State<SellerScreen> {
  late Stream<List<Review>> reviews;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  void _subscribe() {
    // Created once (not in build) so the stream is not restarted
    // on every rebuild.
    reviews = context
        .read<ReviewProvider>()
        .watchSellerReviews(widget.sellerId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seller Profile')),
      body: StreamBuilder<List<Review>>(
        stream: reviews,
        builder: (context, snapshot) {
          final header = <Widget>[
            const CircleAvatar(radius: 36, child: Icon(Icons.person)),
            const SizedBox(height: 12),
            Text(
              widget.sellerName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ];

          if (snapshot.hasError) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...header,
                ErrorView(
                  message: 'Could not load reviews.',
                  onRetry: () => setState(_subscribe),
                ),
              ],
            );
          }

          if (!snapshot.hasData) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...header,
                const LoadingView(message: 'Loading reviews...'),
              ],
            );
          }

          final items = snapshot.data!;
          final average = items.isEmpty
              ? 0.0
              : items.map((r) => r.rating).reduce((a, b) => a + b) /
                  items.length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...header,
              Text(
                '${average.toStringAsFixed(1)} ★  ·  ${items.length} reviews',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              const Text(
                'Buyer reviews',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              if (items.isEmpty)
                const EmptyView(
                  message: 'This seller has no reviews yet.',
                  icon: Icons.star_border,
                )
              else
                ...items.map(
                  (review) => Card(
                    child: ListTile(
                      title: Text(review.authorName),
                      subtitle: Text(
                        review.listingTitle.isEmpty
                            ? review.comment
                            : '${review.listingTitle}\n${review.comment}',
                      ),
                      isThreeLine: review.listingTitle.isNotEmpty,
                      trailing: Text('${review.rating} ★'),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
