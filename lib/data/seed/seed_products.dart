import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../repositories/repository_constants.dart';

/// Seed script to add 10 mock products to Firestore
/// Run this once to populate the database with initial product data
class SeedProducts {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Add 10 mock products to Firestore
  Future<void> seedProducts() async {
    try {
      print('Starting to seed products...');

      final products = _getMockProducts();
      final collectionPath = RepositoryConstants.collection('products');

      for (var product in products) {
        // Use auto-generated document ID
        final docRef = _firestore.collection(collectionPath).doc();
        
        // Create a new product with the auto-generated ID
        final productWithId = ProductModel(
          id: docRef.id,
          name: product.name,
          description: product.description,
          category: product.category,
          categoryId: product.categoryId,
          price: product.price,
          originalPrice: product.originalPrice,
          discountPercent: product.discountPercent,
          rating: product.rating,
          reviewCount: product.reviewCount,
          recommendPercent: product.recommendPercent,
          inStock: product.inStock,
          stockQuantity: product.stockQuantity,
          isNewArrival: product.isNewArrival,
          isFeatured: product.isFeatured,
          images: product.images,
          colors: product.colors,
          sizes: product.sizes,
          specifications: product.specifications,
          createdAt: product.createdAt,
          updatedAt: product.updatedAt,
        );
        
        await docRef.set(productWithId.toFirestore());
        print('Added product: ${product.name} with ID: ${docRef.id}');
      }

      print('Successfully seeded ${products.length} products!');
    } catch (e) {
      print('Error seeding products: $e');
      rethrow;
    }
  }

  /// Generate 10 mock products
  List<ProductModel> _getMockProducts() {
    final now = DateTime.now();

    return [
      ProductModel(
        id: '', // Will be replaced with auto-generated ID
        name: 'Wireless Bluetooth Headphones',
        description: 'Premium noise-cancelling wireless headphones with 30-hour battery life, superior sound quality, and comfortable over-ear design. Perfect for music lovers and professionals.',
        category: 'Electronics',
        categoryId: 'electronics_001', // Replace with actual category ID
        price: 149.99,
        originalPrice: 199.99,
        discountPercent: 25.0,
        rating: 4.5,
        reviewCount: 328,
        recommendPercent: 92.0,
        inStock: true,
        stockQuantity: 45,
        isNewArrival: false,
        isFeatured: true,
        images: [
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400',
          'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=400',
        ],
        colors: [
          ProductColor(name: 'Black', code: '#000000'),
          ProductColor(name: 'Silver', code: '#C0C0C0'),
          ProductColor(name: 'Blue', code: '#0066CC'),
        ],
        sizes: [],
        specifications: {
          'Battery Life': '30 hours',
          'Connectivity': 'Bluetooth 5.0',
          'Weight': '250g',
          'Warranty': '2 years',
        },
        createdAt: now,
        updatedAt: now,
      ),
      ProductModel(
        id: '',
        name: 'Classic Denim Jacket',
        description: 'Timeless denim jacket with a modern fit. Made from premium cotton denim, featuring classic button closure and multiple pockets. A wardrobe essential for any season.',
        category: 'Fashion',
        categoryId: 'fashion_001',
        price: 79.99,
        originalPrice: null,
        discountPercent: null,
        rating: 4.3,
        reviewCount: 156,
        recommendPercent: 88.0,
        inStock: true,
        stockQuantity: 120,
        isNewArrival: true,
        isFeatured: false,
        images: [
          'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=400',
          'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=400',
        ],
        colors: [
          ProductColor(name: 'Light Blue', code: '#ADD8E6'),
          ProductColor(name: 'Dark Blue', code: '#00008B'),
          ProductColor(name: 'Black', code: '#000000'),
        ],
        sizes: ['XS', 'S', 'M', 'L', 'XL', 'XXL'],
        specifications: {
          'Material': '100% Cotton Denim',
          'Fit': 'Regular',
          'Care': 'Machine washable',
          'Origin': 'USA',
        },
        createdAt: now,
        updatedAt: now,
      ),
      ProductModel(
        id: '',
        name: 'Modern Coffee Table',
        description: 'Elegant minimalist coffee table with solid wood construction and sleek design. Features a spacious tabletop and lower shelf for storage. Perfect centerpiece for your living room.',
        category: 'Home & Living',
        categoryId: 'home_001',
        price: 299.99,
        originalPrice: 399.99,
        discountPercent: 25.0,
        rating: 4.7,
        reviewCount: 89,
        recommendPercent: 95.0,
        inStock: true,
        stockQuantity: 15,
        isNewArrival: false,
        isFeatured: true,
        images: [
          'https://images.unsplash.com/photo-1532372320572-cda25653a26d?w=400',
          'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=400',
        ],
        colors: [
          ProductColor(name: 'Walnut', code: '#5C4033'),
          ProductColor(name: 'Oak', code: '#C19A6B'),
          ProductColor(name: 'White', code: '#FFFFFF'),
        ],
        sizes: [],
        specifications: {
          'Dimensions': '120cm x 60cm x 45cm',
          'Material': 'Solid Oak Wood',
          'Weight Capacity': '50kg',
          'Assembly': 'Required',
        },
        createdAt: now,
        updatedAt: now,
      ),
      ProductModel(
        id: '',
        name: 'Organic Skincare Set',
        description: 'Complete 5-piece organic skincare routine including cleanser, toner, serum, moisturizer, and night cream. Made with natural ingredients, cruelty-free and vegan-friendly.',
        category: 'Beauty & Personal Care',
        categoryId: 'beauty_001',
        price: 89.99,
        originalPrice: 129.99,
        discountPercent: 31.0,
        rating: 4.8,
        reviewCount: 412,
        recommendPercent: 96.0,
        inStock: true,
        stockQuantity: 67,
        isNewArrival: true,
        isFeatured: true,
        images: [
          'https://images.unsplash.com/photo-1556228578-0d85b1a4d571?w=400',
          'https://images.unsplash.com/photo-1570194065650-d99fb4bedf0a?w=400',
        ],
        colors: [],
        sizes: [],
        specifications: {
          'Type': 'Complete Set',
          'Skin Type': 'All skin types',
          'Certification': 'Organic & Cruelty-Free',
          'Volume': '5 x 50ml',
        },
        createdAt: now,
        updatedAt: now,
      ),
      ProductModel(
        id: '',
        name: 'Yoga Mat Pro',
        description: 'Professional-grade yoga mat with superior grip and cushioning. Extra thick 6mm design provides excellent support for all yoga styles. Eco-friendly and non-toxic materials.',
        category: 'Sports & Outdoors',
        categoryId: 'sports_001',
        price: 49.99,
        originalPrice: 69.99,
        discountPercent: 29.0,
        rating: 4.6,
        reviewCount: 234,
        recommendPercent: 91.0,
        inStock: true,
        stockQuantity: 88,
        isNewArrival: false,
        isFeatured: false,
        images: [
          'https://images.unsplash.com/photo-1601925260368-ae2f83cf8b7f?w=400',
          'https://images.unsplash.com/photo-1592432678016-e910b452f9a2?w=400',
        ],
        colors: [
          ProductColor(name: 'Purple', code: '#800080'),
          ProductColor(name: 'Blue', code: '#0000FF'),
          ProductColor(name: 'Pink', code: '#FFC0CB'),
          ProductColor(name: 'Green', code: '#008000'),
        ],
        sizes: [],
        specifications: {
          'Thickness': '6mm',
          'Dimensions': '183cm x 61cm',
          'Material': 'TPE (Eco-friendly)',
          'Weight': '1.2kg',
        },
        createdAt: now,
        updatedAt: now,
      ),
      ProductModel(
        id: '',
        name: 'The Art of Programming',
        description: 'Comprehensive guide to modern software development practices. Covers algorithms, data structures, design patterns, and best practices. Perfect for beginners and experienced developers.',
        category: 'Books & Media',
        categoryId: 'books_001',
        price: 39.99,
        originalPrice: null,
        discountPercent: null,
        rating: 4.9,
        reviewCount: 567,
        recommendPercent: 98.0,
        inStock: true,
        stockQuantity: 200,
        isNewArrival: false,
        isFeatured: true,
        images: [
          'https://images.unsplash.com/photo-1532012197267-da84d127e765?w=400',
          'https://images.unsplash.com/photo-1544947950-fa07a98d237f?w=400',
        ],
        colors: [],
        sizes: [],
        specifications: {
          'Pages': '850',
          'Format': 'Hardcover',
          'Publisher': 'Tech Press',
          'Language': 'English',
        },
        createdAt: now,
        updatedAt: now,
      ),
      ProductModel(
        id: '',
        name: 'Building Blocks Set',
        description: 'Creative 500-piece building blocks set for endless imagination. Compatible with major brands, includes instruction booklet for 20 different models. Safe for ages 6+.',
        category: 'Toys & Games',
        categoryId: 'toys_001',
        price: 34.99,
        originalPrice: 44.99,
        discountPercent: 22.0,
        rating: 4.4,
        reviewCount: 178,
        recommendPercent: 87.0,
        inStock: true,
        stockQuantity: 95,
        isNewArrival: true,
        isFeatured: false,
        images: [
          'https://images.unsplash.com/photo-1587654780291-39c9404d746b?w=400',
          'https://images.unsplash.com/photo-1558060370-d644479cb6f7?w=400',
        ],
        colors: [
          ProductColor(name: 'Multi-Color', code: '#FF6347'),
        ],
        sizes: [],
        specifications: {
          'Pieces': '500',
          'Age Range': '6+ years',
          'Material': 'ABS Plastic',
          'Safety': 'Non-toxic, CE certified',
        },
        createdAt: now,
        updatedAt: now,
      ),
      ProductModel(
        id: '',
        name: 'Car Phone Mount',
        description: 'Universal smartphone holder for car dashboard and windshield. 360-degree rotation, strong suction cup, and adjustable arm. Compatible with all phone sizes.',
        category: 'Automotive',
        categoryId: 'automotive_001',
        price: 19.99,
        originalPrice: 29.99,
        discountPercent: 33.0,
        rating: 4.2,
        reviewCount: 445,
        recommendPercent: 85.0,
        inStock: true,
        stockQuantity: 150,
        isNewArrival: false,
        isFeatured: false,
        images: [
          'https://images.unsplash.com/photo-1519389950473-47ba0277781c?w=400',
          'https://images.unsplash.com/photo-1556656793-08538906a9f8?w=400',
        ],
        colors: [
          ProductColor(name: 'Black', code: '#000000'),
          ProductColor(name: 'Silver', code: '#C0C0C0'),
        ],
        sizes: [],
        specifications: {
          'Compatibility': 'All smartphones',
          'Mount Type': 'Suction cup',
          'Rotation': '360 degrees',
          'Material': 'ABS + Silicone',
        },
        createdAt: now,
        updatedAt: now,
      ),
      ProductModel(
        id: '',
        name: 'Gourmet Coffee Beans',
        description: 'Premium single-origin Arabica coffee beans, medium roast. Ethically sourced from Colombian highlands. Rich, smooth flavor with notes of chocolate and caramel. 1kg bag.',
        category: 'Food & Beverages',
        categoryId: 'food_001',
        price: 24.99,
        originalPrice: null,
        discountPercent: null,
        rating: 4.7,
        reviewCount: 289,
        recommendPercent: 93.0,
        inStock: true,
        stockQuantity: 180,
        isNewArrival: false,
        isFeatured: true,
        images: [
          'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=400',
          'https://images.unsplash.com/photo-1447933601403-0c6688de566e?w=400',
        ],
        colors: [],
        sizes: [],
        specifications: {
          'Weight': '1kg',
          'Origin': 'Colombia',
          'Roast': 'Medium',
          'Type': '100% Arabica',
        },
        createdAt: now,
        updatedAt: now,
      ),
      ProductModel(
        id: '',
        name: 'Premium Dog Food',
        description: 'Nutritionally balanced dry dog food for adult dogs. Made with real chicken, vegetables, and essential vitamins. Grain-free formula for sensitive stomachs. 5kg bag.',
        category: 'Pet Supplies',
        categoryId: 'pet_001',
        price: 54.99,
        originalPrice: 64.99,
        discountPercent: 15.0,
        rating: 4.6,
        reviewCount: 312,
        recommendPercent: 90.0,
        inStock: true,
        stockQuantity: 75,
        isNewArrival: true,
        isFeatured: false,
        images: [
          'https://images.unsplash.com/photo-1589924691995-400dc9ecc119?w=400',
          'https://images.unsplash.com/photo-1583337130417-3346a1be7dee?w=400',
        ],
        colors: [],
        sizes: [],
        specifications: {
          'Weight': '5kg',
          'Type': 'Dry Food',
          'Age': 'Adult dogs',
          'Formula': 'Grain-free',
        },
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }
}

/// Standalone function to run the seed script
/// Call this from your main.dart or a separate script
Future<void> runProductSeed() async {
  final seeder = SeedProducts();
  await seeder.seedProducts();
}
