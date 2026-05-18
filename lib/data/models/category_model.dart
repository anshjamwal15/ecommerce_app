import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModel {
  final String id;
  final String name;
  final String description;
  final int itemCount;
  final String? icon;
  final String? imageUrl;
  final bool isFeatured;
  final bool isNew;
  final int displayOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  CategoryModel({
    required this.id,
    required this.name,
    required this.description,
    this.itemCount = 0,
    this.icon,
    this.imageUrl,
    this.isFeatured = false,
    this.isNew = false,
    this.displayOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CategoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CategoryModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      itemCount: data['itemCount'] ?? 0,
      icon: data['icon'],
      imageUrl: data['imageUrl'],
      isFeatured: data['isFeatured'] ?? false,
      isNew: data['isNew'] ?? false,
      displayOrder: data['displayOrder'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'itemCount': itemCount,
      'icon': icon,
      'imageUrl': imageUrl,
      'isFeatured': isFeatured,
      'isNew': isNew,
      'displayOrder': displayOrder,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
