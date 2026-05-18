import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/coupon_model.dart';
import 'repository_constants.dart';

class CouponRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Validate coupon
  Future<CouponModel?> validateCoupon(String couponCode) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('coupons'))
          .where('code', isEqualTo: couponCode.toUpperCase())
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        return null;
      }

      final coupon = CouponModel.fromFirestore(snapshot.docs.first);
      return coupon.isValid ? coupon : null;
    } catch (e) {
      throw Exception('Failed to validate coupon: $e');
    }
  }

  // Get user coupons (available coupons for user)
  Future<List<CouponModel>> getUserCoupons(String userId) async {
    try {
      final now = Timestamp.now();
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('coupons'))
          .where('isActive', isEqualTo: true)
          .where('validUntil', isGreaterThan: now)
          .orderBy('validUntil')
          .get();

      return snapshot.docs
          .map((doc) => CouponModel.fromFirestore(doc))
          .where((coupon) => coupon.isValid)
          .toList();
    } catch (e) {
      throw Exception('Failed to get user coupons: $e');
    }
  }

  // Apply coupon (increment used count)
  Future<void> applyCoupon(String couponId) async {
    try {
      await _firestore.collection(RepositoryConstants.collection('coupons')).doc(couponId).update({
        'usedCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to apply coupon: $e');
    }
  }

  // Get coupon by ID
  Future<CouponModel?> getCouponById(String couponId) async {
    try {
      final doc = await _firestore.collection(RepositoryConstants.collection('coupons')).doc(couponId).get();
      if (doc.exists) {
        return CouponModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get coupon: $e');
    }
  }

  // Get all active coupons
  Future<List<CouponModel>> getActiveCoupons() async {
    try {
      final now = Timestamp.now();
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('coupons'))
          .where('isActive', isEqualTo: true)
          .where('validUntil', isGreaterThan: now)
          .orderBy('validUntil')
          .get();

      return snapshot.docs.map((doc) => CouponModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get active coupons: $e');
    }
  }
}
