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

  /// Returns false if the review was saved offline and will sync later.
  Future<bool> submit(Review review) async {
    if (_submitting) return true; // ignore repeated quick taps
    _submitting = true;
    notifyListeners();
    try {
      return await _service.submit(review);
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }
}
