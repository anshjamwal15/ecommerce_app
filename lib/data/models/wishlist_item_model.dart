import 'package:cloud_firestore/cloud_firestore.dart';

class WishlistItemModel {
  final String id;
  final String productId;
  final String productName;
  final String productImage;
  final double price;
  final DateTime addedAt;

  WishlistItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.price,
    required this.addedAt,
  });

  factory WishlistItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WishlistItemModel(
      id: doc.id,
      productId: data['productId'] ?? '',
      productName: data['productName'] ?? '',
      productImage: data['productImage'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      addedAt: (data['addedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'productName': productName,
      'productImage': productImage,
      'price': price,
      'addedAt': Timestamp.fromDate(addedAt),
    };
  }
}
