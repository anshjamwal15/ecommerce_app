import 'package:flutter/foundation.dart';
import '../data/repositories/review_repository.dart';
import '../data/models/review_model.dart';

class ReviewController extends ChangeNotifier {
  final ReviewRepository _reviewRepository;

  ReviewController({required ReviewRepository reviewRepository})
      : _reviewRepository = reviewRepository;

  List<ReviewModel> _reviews = [];
  ReviewModel? _userReview;
  bool _isLoading = false;
  String? _errorMessage;

  List<ReviewModel> get reviews => _reviews;
  ReviewModel? get userReview => _userReview;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get averageRating {
    if (_reviews.isEmpty) return 0.0;
    final total = _reviews.fold(0.0, (sum, review) => sum + review.rating);
    return total / _reviews.length;
  }

  Future<void> loadProductReviews(String productId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _reviews = await _reviewRepository.getProductReviews(productId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Stream<List<ReviewModel>> getProductReviewsStream(String productId) {
    return _reviewRepository.getProductReviewsStream(productId);
  }

  Future<String?> addReview(String productId, ReviewModel review) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final reviewId = await _reviewRepository.addReview(productId, review);
      await loadProductReviews(productId);

      _isLoading = false;
      notifyListeners();
      return reviewId;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateReview({
    required String productId,
    required String reviewId,
    required Map<String, dynamic> data,
  }) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _reviewRepository.updateReview(
        productId: productId,
        reviewId: reviewId,
        data: data,
      );
      await loadProductReviews(productId);

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteReview(String productId, String reviewId) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _reviewRepository.deleteReview(productId, reviewId);
      await loadProductReviews(productId);

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> markReviewHelpful(String productId, String reviewId) async {
    try {
      await _reviewRepository.markReviewHelpful(productId, reviewId);
      await loadProductReviews(productId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> loadUserReview(String productId, String userId) async {
    try {
      _userReview = await _reviewRepository.getUserReview(productId, userId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> hasUserReviewed(String productId, String userId) async {
    try {
      return await _reviewRepository.hasUserReviewed(productId, userId);
    } catch (e) {
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
