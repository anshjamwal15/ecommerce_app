import 'package:cloud_firestore/cloud_firestore.dart';

class ProductColor {
  final String name;
  final String code;

  ProductColor({required this.name, required this.code});

  factory ProductColor.fromMap(Map<String, dynamic> map) {
    return ProductColor(
      name: map['name'] ?? '',
      code: map['code'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'code': code,
    };
  }
}

class ProductModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String categoryId;
  final double price;
  final double? originalPrice;
  final double? discountPercent;
  final double rating;
  final int reviewCount;
  final double? recommendPercent;
  final bool inStock;
  final int stockQuantity;
  final bool isNewArrival;
  final bool isFeatured;
  final List<String> images;
  final List<ProductColor> colors;
  final List<String> sizes;
  final Map<String, String> specifications;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.categoryId,
    required this.price,
    this.originalPrice,
    this.discountPercent,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.recommendPercent,
    this.inStock = true,
    this.stockQuantity = 0,
    this.isNewArrival = false,
    this.isFeatured = false,
    required this.images,
    required this.colors,
    required this.sizes,
    required this.specifications,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Maps Fake Store REST JSON (`title`, `image`, nested `rating`) to app model.
  factory ProductModel.fromFakeStoreJson(Map<String, dynamic> json) {
    final idVal = json['id'];
    final id = idVal == null ? '' : idVal.toString();
    double rate = 0;
    var reviewCount = 0;
    final ratingVal = json['rating'];
    if (ratingVal is Map<String, dynamic>) {
      rate = ((ratingVal['rate'] ?? 0) as num).toDouble();
      final c = ratingVal['count'];
      reviewCount =
          c is int ? c : int.tryParse(c?.toString() ?? '') ?? 0;
    }
    final image = json['image']?.toString() ?? '';
    final categorySlug = json['category']?.toString() ?? '';
    final price = ((json['price'] ?? 0) as num).toDouble();
    final now = DateTime.now();

    return ProductModel(
      id: id,
      name: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: _humanizeCatalogCategorySlug(categorySlug),
      categoryId: categorySlug,
      price: price,
      rating: rate,
      reviewCount: reviewCount,
      images: image.isEmpty ? [] : [image],
      colors: [],
      sizes: [],
      specifications: {},
      createdAt: now,
      updatedAt: now,
    );
  }

  static String _humanizeCatalogCategorySlug(String slug) {
    final s = slug.trim();
    if (s.isEmpty) return '';
    return s
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map(
          (word) =>
              '${word.substring(0, 1).toUpperCase()}${word.length > 1 ? word.substring(1).toLowerCase() : ''}',
        )
        .join(' ');
  }

  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      categoryId: data['categoryId'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      originalPrice: data['originalPrice']?.toDouble(),
      discountPercent: data['discountPercent']?.toDouble(),
      rating: (data['rating'] ?? 0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      recommendPercent: data['recommendPercent']?.toDouble(),
      inStock: data['inStock'] ?? true,
      stockQuantity: data['stockQuantity'] ?? 0,
      isNewArrival: data['isNewArrival'] ?? false,
      isFeatured: data['isFeatured'] ?? false,
      images: List<String>.from(data['images'] ?? []),
      colors: (data['colors'] as List<dynamic>?)
              ?.map((e) => ProductColor.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      sizes: List<String>.from(data['sizes'] ?? []),
      specifications: Map<String, String>.from(data['specifications'] ?? {}),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'categoryId': categoryId,
      'price': price,
      'originalPrice': originalPrice,
      'discountPercent': discountPercent,
      'rating': rating,
      'reviewCount': reviewCount,
      'recommendPercent': recommendPercent,
      'inStock': inStock,
      'stockQuantity': stockQuantity,
      'isNewArrival': isNewArrival,
      'isFeatured': isFeatured,
      'images': images,
      'colors': colors.map((c) => c.toMap()).toList(),
      'sizes': sizes,
      'specifications': specifications,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
