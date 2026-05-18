import 'package:cloud_firestore/cloud_firestore.dart';

enum DiscountType {
  percentage,
  fixed;

  static DiscountType fromString(String type) {
    switch (type) {
      case 'percentage':
        return DiscountType.percentage;
      case 'fixed':
        return DiscountType.fixed;
      default:
        return DiscountType.percentage;
    }
  }

  String toFirestore() {
    switch (this) {
      case DiscountType.percentage:
        return 'percentage';
      case DiscountType.fixed:
        return 'fixed';
    }
  }
}

class CouponModel {
  final String id;
  final String code;
  final String description;
  final DiscountType discountType;
  final double discountValue;
  final double minOrderValue;
  final double? maxDiscount;
  final bool isActive;
  final DateTime validFrom;
  final DateTime validUntil;
  final int usageLimit;
  final int usedCount;
  final DateTime createdAt;

  CouponModel({
    required this.id,
    required this.code,
    required this.description,
    required this.discountType,
    required this.discountValue,
    this.minOrderValue = 0,
    this.maxDiscount,
    this.isActive = true,
    required this.validFrom,
    required this.validUntil,
    this.usageLimit = 0,
    this.usedCount = 0,
    required this.createdAt,
  });

  factory CouponModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CouponModel(
      id: doc.id,
      code: data['code'] ?? '',
      description: data['description'] ?? '',
      discountType: DiscountType.fromString(data['discountType'] ?? 'percentage'),
      discountValue: (data['discountValue'] ?? 0).toDouble(),
      minOrderValue: (data['minOrderValue'] ?? 0).toDouble(),
      maxDiscount: data['maxDiscount']?.toDouble(),
      isActive: data['isActive'] ?? true,
      validFrom: (data['validFrom'] as Timestamp).toDate(),
      validUntil: (data['validUntil'] as Timestamp).toDate(),
      usageLimit: data['usageLimit'] ?? 0,
      usedCount: data['usedCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'code': code,
      'description': description,
      'discountType': discountType.toFirestore(),
      'discountValue': discountValue,
      'minOrderValue': minOrderValue,
      'maxDiscount': maxDiscount,
      'isActive': isActive,
      'validFrom': Timestamp.fromDate(validFrom),
      'validUntil': Timestamp.fromDate(validUntil),
      'usageLimit': usageLimit,
      'usedCount': usedCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  bool get isValid {
    final now = DateTime.now();
    return isActive &&
        now.isAfter(validFrom) &&
        now.isBefore(validUntil) &&
        (usageLimit == 0 || usedCount < usageLimit);
  }

  double calculateDiscount(double orderValue) {
    if (!isValid || orderValue < minOrderValue) {
      return 0;
    }

    double discount = 0;
    if (discountType == DiscountType.percentage) {
      discount = orderValue * (discountValue / 100);
      if (maxDiscount != null && discount > maxDiscount!) {
        discount = maxDiscount!;
      }
    } else {
      discount = discountValue;
    }

    return discount;
  }
}
