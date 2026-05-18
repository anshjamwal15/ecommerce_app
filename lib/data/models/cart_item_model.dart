import 'package:cloud_firestore/cloud_firestore.dart';

class CartItemModel {
  final String id;
  final String productId;
  final String productName;
  final String productImage;
  final String? variant;
  final String? color;
  final String? size;
  final double price;
  final int quantity;
  final DateTime addedAt;
  final double? rating;

  CartItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productImage,
    this.variant,
    this.color,
    this.size,
    required this.price,
    required this.quantity,
    required this.addedAt,
    this.rating,
  });

  factory CartItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CartItemModel(
      id: doc.id,
      productId: data['productId'] ?? '',
      productName: data['productName'] ?? '',
      productImage: data['productImage'] ?? '',
      variant: data['variant'],
      color: data['color'],
      size: data['size'],
      price: (data['price'] ?? 0).toDouble(),
      quantity: data['quantity'] ?? 1,
      addedAt: (data['addedAt'] as Timestamp).toDate(),
      rating: data['rating'] != null ? (data['rating'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'productName': productName,
      'productImage': productImage,
      'variant': variant,
      'color': color,
      'size': size,
      'price': price,
      'quantity': quantity,
      'addedAt': Timestamp.fromDate(addedAt),
      'rating': rating,
    };
  }

  double get totalPrice => price * quantity;

  CartItemModel copyWith({
    String? id,
    String? productId,
    String? productName,
    String? productImage,
    String? variant,
    String? color,
    String? size,
    double? price,
    int? quantity,
    DateTime? addedAt,
    double? rating,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productImage: productImage ?? this.productImage,
      variant: variant ?? this.variant,
      color: color ?? this.color,
      size: size ?? this.size,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      addedAt: addedAt ?? this.addedAt,
      rating: rating ?? this.rating,
    );
  }
}
