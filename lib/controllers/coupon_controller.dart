import 'package:flutter/foundation.dart';
import '../data/repositories/coupon_repository.dart';
import '../data/models/coupon_model.dart';

class CouponController extends ChangeNotifier {
  final CouponRepository _couponRepository;

  CouponController({required CouponRepository couponRepository})
      : _couponRepository = couponRepository;

  List<CouponModel> _availableCoupons = [];
  CouponModel? _appliedCoupon;
  bool _isLoading = false;
  String? _errorMessage;

  List<CouponModel> get availableCoupons => _availableCoupons;
  CouponModel? get appliedCoupon => _appliedCoupon;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasCouponApplied => _appliedCoupon != null;

  Future<void> loadUserCoupons(String userId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _availableCoupons = await _couponRepository.getUserCoupons(userId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> validateAndApplyCoupon(String couponCode) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final coupon = await _couponRepository.validateCoupon(couponCode);

      if (coupon == null) {
        _errorMessage = 'Invalid or expired coupon code';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _appliedCoupon = coupon;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> applyCoupon(String couponId) async {
    try {
      await _couponRepository.applyCoupon(couponId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void removeCoupon() {
    _appliedCoupon = null;
    notifyListeners();
  }

  double calculateDiscount(double orderValue) {
    if (_appliedCoupon == null) return 0.0;
    return _appliedCoupon!.calculateDiscount(orderValue);
  }

  double calculateFinalAmount(double orderValue) {
    final discount = calculateDiscount(orderValue);
    return orderValue - discount;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
