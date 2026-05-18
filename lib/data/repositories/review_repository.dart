import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review_model.dart';
import 'repository_constants.dart';

class ReviewRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get product reviews
  Future<List<ReviewModel>> getProductReviews(String productId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('products'))
          .doc(productId)
          .collection('reviews')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => ReviewModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get product reviews: $e');
    }
  }

  // Get product reviews stream
  Stream<List<ReviewModel>> getProductReviewsStream(String productId) {
    return _firestore
        .collection(RepositoryConstants.collection('products'))
        .doc(productId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ReviewModel.fromFirestore(doc)).toList());
  }

  // Add review
  Future<String> addReview(String productId, ReviewModel review) async {
    try {
      final docRef = await _firestore
          .collection(RepositoryConstants.collection('products'))
          .doc(productId)
          .collection('reviews')
          .add(review.toFirestore());

      // Update product rating and review count
      await _updateProductRating(productId);

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add review: $e');
    }
  }

  // Update review
  Future<void> updateReview({
    required String productId,
    required String reviewId,
    required Map<String, dynamic> data,
  }) async {
    try {
      data['updatedAt'] = Timestamp.now();
      await _firestore
          .collection(RepositoryConstants.collection('products'))
          .doc(productId)
          .collection('reviews')
          .doc(reviewId)
          .update(data);

      // Update product rating
      await _updateProductRating(productId);
    } catch (e) {
      throw Exception('Failed to update review: $e');
    }
  }

  // Delete review
  Future<void> deleteReview(String productId, String reviewId) async {
    try {
      await _firestore
          .collection(RepositoryConstants.collection('products'))
          .doc(productId)
          .collection('reviews')
          .doc(reviewId)
          .delete();

      // Update product rating
      await _updateProductRating(productId);
    } catch (e) {
      throw Exception('Failed to delete review: $e');
    }
  }

  // Mark review as helpful
  Future<void> markReviewHelpful(String productId, String reviewId) async {
    try {
      await _firestore
          .collection(RepositoryConstants.collection('products'))
          .doc(productId)
          .collection('reviews')
          .doc(reviewId)
          .update({
        'helpfulCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to mark review as helpful: $e');
    }
  }

  // Get user's review for a product
  Future<ReviewModel?> getUserReview(String productId, String userId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('products'))
          .doc(productId)
          .collection('reviews')
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return ReviewModel.fromFirestore(snapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user review: $e');
    }
  }

  // Check if user has reviewed product
  Future<bool> hasUserReviewed(String productId, String userId) async {
    try {
      final review = await getUserReview(productId, userId);
      return review != null;
    } catch (e) {
      throw Exception('Failed to check if user has reviewed: $e');
    }
  }

  // Private helper to update product rating
  Future<void> _updateProductRating(String productId) async {
    try {
      final reviews = await getProductReviews(productId);
      
      if (reviews.isEmpty) {
        await _firestore.collection(RepositoryConstants.collection('products')).doc(productId).update({
          'rating': 0.0,
          'reviewCount': 0,
        });
        return;
      }

      final totalRating = reviews.fold(0.0, (sum, review) => sum + review.rating);
      final averageRating = totalRating / reviews.length;

      await _firestore.collection(RepositoryConstants.collection('products')).doc(productId).update({
        'rating': averageRating,
        'reviewCount': reviews.length,
      });
    } catch (e) {
      // Log error but don't throw to avoid blocking review operations
      print('Failed to update product rating: $e');
    }
  }
}
