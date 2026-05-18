import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import 'repository_constants.dart';

class ProductRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all products with pagination
  Future<List<ProductModel>> getAllProducts({
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore
          .collection(RepositoryConstants.collection('products'))
          .orderBy('createdAt', descending: true)
          .limit(limit);

      // If lastDocument is provided, start after it for pagination
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get products: $e');
    }
  }

  // Get the last document snapshot for pagination
  Future<DocumentSnapshot?> getLastProductDocument({
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore
          .collection(RepositoryConstants.collection('products'))
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.get();
      return snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
    } catch (e) {
      throw Exception('Failed to get last product document: $e');
    }
  }

  // Get all products stream
  Stream<List<ProductModel>> getAllProductsStream() {
    return _firestore
        .collection(RepositoryConstants.collection('products'))
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList());
  }

  // Get product by ID
  Future<ProductModel?> getProductById(String productId) async {
    try {
      final doc = await _firestore.collection(RepositoryConstants.collection('products')).doc(productId).get();
      if (doc.exists) {
        return ProductModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get product: $e');
    }
  }

  // Get product by ID stream
  Stream<ProductModel?> getProductByIdStream(String productId) {
    return _firestore
        .collection(RepositoryConstants.collection('products'))
        .doc(productId)
        .snapshots()
        .map((doc) => doc.exists ? ProductModel.fromFirestore(doc) : null);
  }

  // Get products by category
  Future<List<ProductModel>> getProductsByCategory(String categoryId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('products'))
          .where('categoryId', isEqualTo: categoryId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get products by category: $e');
    }
  }

  // Get featured products
  Future<List<ProductModel>> getFeaturedProducts({
    int limit = 10,
    String? category,
  }) async {
    try {
      Query query = _firestore
          .collection(RepositoryConstants.collection('products'))
          .orderBy('createdAt', descending: true);

      // Filter by category name if provided
      if (category != null && category.isNotEmpty && category != 'all') {
        query = query.where('category', isEqualTo: category);
      }

      query = query.limit(limit);

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get featured products: $e');
    }
  }

  // Get new arrivals
  Future<List<ProductModel>> getNewArrivals({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('products'))
          .where('isNewArrival', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get new arrivals: $e');
    }
  }

  /// Search products by name, category, and description
  /// 
  /// This method performs a comprehensive search across multiple fields:
  /// - Product name
  /// - Category name
  /// - Product description
  /// 
  /// The search is case-insensitive and returns results sorted by relevance:
  /// 1. Exact name matches
  /// 2. Names starting with the query
  /// 3. Exact category matches
  /// 4. Categories starting with the query
  /// 5. Partial matches in any field
  /// 
  /// Note: This method fetches all products and filters client-side.
  /// For large datasets, consider using [advancedSearch] with filters
  /// or implementing pagination.
  /// 
  /// Example:
  /// ```dart
  /// final results = await repository.searchProducts('nike shoes');
  /// ```
  Future<List<ProductModel>> searchProducts(String searchQuery) async {
    try {
      if (searchQuery.isEmpty) {
        return [];
      }

      // Convert search query to lowercase for case-insensitive search
      final query = searchQuery.toLowerCase().trim();

      // Fetch all products (you may want to add pagination or limit for large datasets)
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('products'))
          .get();

      // Filter products client-side to search both name and category
      final products = snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .where((product) {
            final nameLower = product.name.toLowerCase();
            final categoryLower = product.category.toLowerCase();
            final descriptionLower = product.description.toLowerCase();
            
            // Search in name, category, and description
            return nameLower.contains(query) ||
                   categoryLower.contains(query) ||
                   descriptionLower.contains(query);
          })
          .toList();

      // Sort by relevance (exact matches first, then partial matches)
      products.sort((a, b) {
        final aNameLower = a.name.toLowerCase();
        final bNameLower = b.name.toLowerCase();
        final aCategoryLower = a.category.toLowerCase();
        final bCategoryLower = b.category.toLowerCase();

        // Exact name match gets highest priority
        if (aNameLower == query && bNameLower != query) return -1;
        if (bNameLower == query && aNameLower != query) return 1;

        // Name starts with query gets second priority
        if (aNameLower.startsWith(query) && !bNameLower.startsWith(query)) return -1;
        if (bNameLower.startsWith(query) && !aNameLower.startsWith(query)) return 1;

        // Category exact match gets third priority
        if (aCategoryLower == query && bCategoryLower != query) return -1;
        if (bCategoryLower == query && aCategoryLower != query) return 1;

        // Category starts with query gets fourth priority
        if (aCategoryLower.startsWith(query) && !bCategoryLower.startsWith(query)) return -1;
        if (bCategoryLower.startsWith(query) && !aCategoryLower.startsWith(query)) return 1;

        // Default: sort by creation date (newest first)
        return b.createdAt.compareTo(a.createdAt);
      });

      return products;
    } catch (e) {
      throw Exception('Failed to search products: $e');
    }
  }

  /// Search products by name only (server-side filtering)
  /// 
  /// This method uses Firestore's built-in text search capabilities
  /// to search only the product name field. It's more efficient than
  /// [searchProducts] for large datasets but only searches one field.
  /// 
  /// The search is case-sensitive and uses Firestore's range queries.
  /// 
  /// Example:
  /// ```dart
  /// final results = await repository.searchProductsByName('Nike');
  /// ```
  Future<List<ProductModel>> searchProductsByName(String searchQuery) async {
    try {
      if (searchQuery.isEmpty) {
        return [];
      }

      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('products'))
          .where('name', isGreaterThanOrEqualTo: searchQuery)
          .where('name', isLessThanOrEqualTo: '$searchQuery\uf8ff')
          .get();

      return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to search products by name: $e');
    }
  }

  /// Search products by category name (server-side filtering)
  /// 
  /// This method searches products by their category name using
  /// Firestore's range queries. More efficient for large datasets.
  /// 
  /// Example:
  /// ```dart
  /// final results = await repository.searchProductsByCategory('Shoes');
  /// ```
  Future<List<ProductModel>> searchProductsByCategory(String categoryName) async {
    try {
      if (categoryName.isEmpty) {
        return [];
      }

      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('products'))
          .where('category', isGreaterThanOrEqualTo: categoryName)
          .where('category', isLessThanOrEqualTo: '$categoryName\uf8ff')
          .get();

      return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to search products by category: $e');
    }
  }

  /// Advanced search with multiple criteria
  /// 
  /// Combines server-side filtering with client-side text search for
  /// optimal performance. Allows filtering by:
  /// - Text search (name, category, description)
  /// - Category ID
  /// - Price range (min/max)
  /// - Stock availability
  /// - Result limit
  /// 
  /// Server-side filters are applied first for efficiency, then
  /// text search is performed client-side on the filtered results.
  /// 
  /// Example:
  /// ```dart
  /// final results = await repository.advancedSearch(
  ///   searchQuery: 'running',
  ///   categoryId: 'shoes-123',
  ///   minPrice: 50.0,
  ///   maxPrice: 200.0,
  ///   inStock: true,
  ///   limit: 20,
  /// );
  /// ```
  Future<List<ProductModel>> advancedSearch({
    String? searchQuery,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    bool? inStock,
    int? limit,
  }) async {
    try {
      Query query = _firestore.collection(RepositoryConstants.collection('products'));

      // Apply category filter if provided
      if (categoryId != null && categoryId.isNotEmpty) {
        query = query.where('categoryId', isEqualTo: categoryId);
      }

      // Apply stock filter if provided
      if (inStock != null) {
        query = query.where('inStock', isEqualTo: inStock);
      }

      // Apply price filters if provided
      if (minPrice != null) {
        query = query.where('price', isGreaterThanOrEqualTo: minPrice);
      }

      if (maxPrice != null) {
        query = query.where('price', isLessThanOrEqualTo: maxPrice);
      }

      query = query.orderBy('createdAt', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      var products = snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();

      // Apply text search filter client-side if search query is provided
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final queryLower = searchQuery.toLowerCase().trim();
        products = products.where((product) {
          final nameLower = product.name.toLowerCase();
          final categoryLower = product.category.toLowerCase();
          final descriptionLower = product.description.toLowerCase();
          
          return nameLower.contains(queryLower) ||
                 categoryLower.contains(queryLower) ||
                 descriptionLower.contains(queryLower);
        }).toList();

        // Sort by relevance
        products.sort((a, b) {
          final aNameLower = a.name.toLowerCase();
          final bNameLower = b.name.toLowerCase();

          if (aNameLower == queryLower && bNameLower != queryLower) return -1;
          if (bNameLower == queryLower && aNameLower != queryLower) return 1;
          if (aNameLower.startsWith(queryLower) && !bNameLower.startsWith(queryLower)) return -1;
          if (bNameLower.startsWith(queryLower) && !aNameLower.startsWith(queryLower)) return 1;

          return b.createdAt.compareTo(a.createdAt);
        });
      }

      return products;
    } catch (e) {
      throw Exception('Failed to perform advanced search: $e');
    }
  }

  // Get products by price range
  Future<List<ProductModel>> getProductsByPriceRange({
    required double minPrice,
    required double maxPrice,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('products'))
          .where('price', isGreaterThanOrEqualTo: minPrice)
          .where('price', isLessThanOrEqualTo: maxPrice)
          .orderBy('price')
          .get();

      return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get products by price range: $e');
    }
  }

  // Get products with filters
  Future<List<ProductModel>> getProductsWithFilters({
    String? categoryId,
    String? category,
    double? minPrice,
    double? maxPrice,
    bool? inStock,
    int? limit,
  }) async {
    try {
      Query query = _firestore.collection(RepositoryConstants.collection('products'));

      // Filter by categoryId if provided
      if (categoryId != null && categoryId.isNotEmpty) {
        query = query.where('categoryId', isEqualTo: categoryId);
      }

      // Filter by category name if provided
      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }

      if (inStock != null) {
        query = query.where('inStock', isEqualTo: inStock);
      }

      if (minPrice != null) {
        query = query.where('price', isGreaterThanOrEqualTo: minPrice);
      }

      if (maxPrice != null) {
        query = query.where('price', isLessThanOrEqualTo: maxPrice);
      }

      query = query.orderBy('createdAt', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get products with filters: $e');
    }
  }

  // Check product stock
  Future<bool> checkProductStock(String productId, int quantity) async {
    try {
      final product = await getProductById(productId);
      if (product == null) return false;
      return product.inStock && product.stockQuantity >= quantity;
    } catch (e) {
      throw Exception('Failed to check product stock: $e');
    }
  }
}
