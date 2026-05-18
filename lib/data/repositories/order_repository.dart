import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
import 'repository_constants.dart';

class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create order
  Future<String> createOrder(OrderModel order) async {
    try {
      final docRef = await _firestore.collection(RepositoryConstants.collection('orders')).add(order.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  // Get user orders
  Future<List<OrderModel>> getUserOrders(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('orders'))
          .where('userId', isEqualTo: userId)
          .orderBy('placedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get user orders: $e');
    }
  }

  // Get user orders stream
  Stream<List<OrderModel>> getUserOrdersStream(String userId) {
    return _firestore
        .collection(RepositoryConstants.collection('orders'))
        .where('userId', isEqualTo: userId)
        .orderBy('placedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList());
  }

  // Get order by ID
  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final doc = await _firestore.collection(RepositoryConstants.collection('orders')).doc(orderId).get();
      if (doc.exists) {
        return OrderModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get order: $e');
    }
  }

  // Get order by ID stream
  Stream<OrderModel?> getOrderByIdStream(String orderId) {
    return _firestore
        .collection(RepositoryConstants.collection('orders'))
        .doc(orderId)
        .snapshots()
        .map((doc) => doc.exists ? OrderModel.fromFirestore(doc) : null);
  }

  // Get orders by status
  Future<List<OrderModel>> getOrdersByStatus(String userId, OrderStatus status) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('orders'))
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: status.toFirestore())
          .orderBy('placedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get orders by status: $e');
    }
  }

  // Get active orders
  Future<List<OrderModel>> getActiveOrders(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('orders'))
          .where('userId', isEqualTo: userId)
          .where('status', whereIn: ['pending', 'processing', 'on_the_way'])
          .orderBy('placedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get active orders: $e');
    }
  }

  // Get delivered orders
  Future<List<OrderModel>> getDeliveredOrders(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('orders'))
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'delivered')
          .orderBy('placedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get delivered orders: $e');
    }
  }

  // Update order status
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      await _firestore.collection(RepositoryConstants.collection('orders')).doc(orderId).update({
        'status': status.toFirestore(),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to update order status: $e');
    }
  }

  // Cancel order
  Future<void> cancelOrder(String orderId) async {
    try {
      await updateOrderStatus(orderId, OrderStatus.cancelled);
    } catch (e) {
      throw Exception('Failed to cancel order: $e');
    }
  }

  // Update tracking number
  Future<void> updateTrackingNumber(String orderId, String trackingNumber) async {
    try {
      await _firestore.collection(RepositoryConstants.collection('orders')).doc(orderId).update({
        'trackingNumber': trackingNumber,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to update tracking number: $e');
    }
  }

  // Batch update order status
  Future<void> batchUpdateOrderStatus(List<String> orderIds, OrderStatus status) async {
    try {
      final batch = _firestore.batch();
      for (var orderId in orderIds) {
        final docRef = _firestore.collection(RepositoryConstants.collection('orders')).doc(orderId);
        batch.update(docRef, {
          'status': status.toFirestore(),
          'updatedAt': Timestamp.now(),
        });
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to batch update order status: $e');
    }
  }
}
