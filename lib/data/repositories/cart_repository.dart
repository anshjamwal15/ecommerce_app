import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item_model.dart';
import 'repository_constants.dart';

class CartRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get cart items
  Future<List<CartItemModel>> getCartItems(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('cart')
          .orderBy('addedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => CartItemModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get cart items: $e');
    }
  }

  // Get cart items stream
  Stream<List<CartItemModel>> getCartItemsStream(String userId) {
    return _firestore
        .collection(RepositoryConstants.collection('users'))
        .doc(userId)
        .collection('cart')
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => CartItemModel.fromFirestore(doc)).toList());
  }

  // Add to cart
  Future<void> addToCart(String userId, CartItemModel cartItem) async {
    try {
      // Check if the same product with same variant/color/size already exists
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('cart')
          .where('productId', isEqualTo: cartItem.productId)
          .get();

      // Find exact match (same variant, color, size)
      DocumentSnapshot? existingDoc;
      
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data['variant'] == cartItem.variant &&
            data['color'] == cartItem.color &&
            data['size'] == cartItem.size) {
          existingDoc = doc;
          break;
        }
      }

      // If found, update quantity instead of adding new item
      if (existingDoc != null) {
        final existingData = existingDoc.data() as Map<String, dynamic>;
        final currentQuantity = existingData['quantity'] as int? ?? 0;
        final newQuantity = currentQuantity + cartItem.quantity;
        await existingDoc.reference.update({'quantity': newQuantity});
        return;
      }

      // Add as new cart item
      await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('cart')
          .add(cartItem.toFirestore());
    } catch (e) {
      throw Exception('Failed to add to cart: $e');
    }
  }

  // Update cart item quantity
  Future<void> updateCartItemQuantity({
    required String userId,
    required String cartItemId,
    required int quantity,
  }) async {
    try {
      await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('cart')
          .doc(cartItemId)
          .update({'quantity': quantity});
    } catch (e) {
      throw Exception('Failed to update cart item quantity: $e');
    }
  }

  // Remove from cart
  Future<void> removeFromCart(String userId, String cartItemId) async {
    try {
      await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('cart')
          .doc(cartItemId)
          .delete();
    } catch (e) {
      throw Exception('Failed to remove from cart: $e');
    }
  }

  // Clear cart
  Future<void> clearCart(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('cart')
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to clear cart: $e');
    }
  }

  // Get cart total
  Future<double> getCartTotal(String userId) async {
    try {
      final items = await getCartItems(userId);
      return items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);
    } catch (e) {
      throw Exception('Failed to get cart total: $e');
    }
  }

  // Get cart item count
  Future<int> getCartItemCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('cart')
          .get();

      return snapshot.docs.fold<int>(
          0, (sum, doc) => sum + ((doc.data()['quantity'] ?? 1) as int));
    } catch (e) {
      throw Exception('Failed to get cart item count: $e');
    }
  }

  // Check if product is in cart
  Future<bool> isProductInCart(String userId, String productId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('cart')
          .where('productId', isEqualTo: productId)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw Exception('Failed to check if product is in cart: $e');
    }
  }

  // Check if exact product variant is in cart
  Future<bool> isProductVariantInCart({
    required String userId,
    required String productId,
    String? variant,
    String? color,
    String? size,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('cart')
          .where('productId', isEqualTo: productId)
          .get();

      // Check for exact match
      return snapshot.docs.any((doc) {
        final data = doc.data();
        return data['variant'] == variant &&
            data['color'] == color &&
            data['size'] == size;
      });
    } catch (e) {
      throw Exception('Failed to check if product variant is in cart: $e');
    }
  }

  // Get cart item by product ID and variant
  Future<CartItemModel?> getCartItemByProductVariant({
    required String userId,
    required String productId,
    String? variant,
    String? color,
    String? size,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('cart')
          .where('productId', isEqualTo: productId)
          .get();

      // Find exact match
      for (var doc in snapshot.docs) {
        final data = doc.data();
        if (data['variant'] == variant &&
            data['color'] == color &&
            data['size'] == size) {
          return CartItemModel.fromFirestore(doc);
        }
      }

      return null;
    } catch (e) {
      throw Exception('Failed to get cart item: $e');
    }
  }

  // Batch add to cart
  Future<void> batchAddToCart(String userId, List<CartItemModel> items) async {
    try {
      final batch = _firestore.batch();
      final cartRef = _firestore.collection(RepositoryConstants.collection('users')).doc(userId).collection('cart');

      for (var item in items) {
        final docRef = cartRef.doc();
        batch.set(docRef, item.toFirestore());
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to batch add to cart: $e');
    }
  }
}
