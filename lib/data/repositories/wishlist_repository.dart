import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/wishlist_item_model.dart';
import 'repository_constants.dart';

class WishlistRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get wishlist items
  Future<List<WishlistItemModel>> getWishlistItems(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('wishlist')
          .orderBy('addedAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => WishlistItemModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get wishlist items: $e');
    }
  }

  // Get wishlist items stream
  Stream<List<WishlistItemModel>> getWishlistItemsStream(String userId) {
    return _firestore
        .collection(RepositoryConstants.collection('users'))
        .doc(userId)
        .collection('wishlist')
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => WishlistItemModel.fromFirestore(doc))
            .toList());
  }

  // Add to wishlist
  Future<void> addToWishlist(String userId, WishlistItemModel item) async {
    try {
      // Check if already in wishlist
      final exists = await isInWishlist(userId, item.productId);
      if (exists) {
        throw Exception('Product already in wishlist');
      }

      await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('wishlist')
          .add(item.toFirestore());
    } catch (e) {
      throw Exception('Failed to add to wishlist: $e');
    }
  }

  // Remove from wishlist
  Future<void> removeFromWishlist(String userId, String wishlistItemId) async {
    try {
      await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('wishlist')
          .doc(wishlistItemId)
          .delete();
    } catch (e) {
      throw Exception('Failed to remove from wishlist: $e');
    }
  }

  // Remove product from wishlist by product ID
  Future<void> removeProductFromWishlist(String userId, String productId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('wishlist')
          .where('productId', isEqualTo: productId)
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to remove product from wishlist: $e');
    }
  }

  // Check if product is in wishlist
  Future<bool> isInWishlist(String userId, String productId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('wishlist')
          .where('productId', isEqualTo: productId)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw Exception('Failed to check wishlist: $e');
    }
  }

  // Get wishlist item count
  Future<int> getWishlistItemCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('wishlist')
          .get();

      return snapshot.docs.length;
    } catch (e) {
      throw Exception('Failed to get wishlist item count: $e');
    }
  }

  // Clear wishlist
  Future<void> clearWishlist(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('wishlist')
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to clear wishlist: $e');
    }
  }
}
