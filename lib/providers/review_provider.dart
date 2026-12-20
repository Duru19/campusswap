import 'package:flutter/foundation.dart';

import '../models/review.dart';
import '../services/review_service.dart';

/// Gives screens access to seller reviews without touching Firestore.
class ReviewProvider extends ChangeNotifier {
  ReviewProvider(this._service);

  final ReviewService _service;
  bool _submitting = false;

  bool get isSubmitting => _submitting;

  Stream<List<Review>> watchSellerReviews(String sellerId) =>
      _service.watchSellerReviews(sellerId);

  Future<void> submit(Review review) async {
    _submitting = true;
    notifyListeners();
    try {
      await _service.submit(review);
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }
}
