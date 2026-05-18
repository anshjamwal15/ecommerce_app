import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';
import '../repositories/repository_constants.dart';

/// Seed script to add 10 mock categories to Firestore
/// Run this once to populate the database with initial category data
class SeedCategories {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Add 10 mock categories to Firestore
  Future<void> seedCategories() async {
    try {
      print('Starting to seed categories...');

      final categories = _getMockCategories();
      final collectionPath = RepositoryConstants.collection('categories');

      for (var category in categories) {
        // Use auto-generated document ID
        final docRef = _firestore.collection(collectionPath).doc();
        
        // Create a new category with the auto-generated ID
        final categoryWithId = CategoryModel(
          id: docRef.id,
          name: category.name,
          description: category.description,
          itemCount: category.itemCount,
          icon: category.icon,
          imageUrl: category.imageUrl,
          isFeatured: category.isFeatured,
          isNew: category.isNew,
          displayOrder: category.displayOrder,
          createdAt: category.createdAt,
          updatedAt: category.updatedAt,
        );
        
        await docRef.set(categoryWithId.toFirestore());
        print('Added category: ${category.name} with ID: ${docRef.id}');
      }

      print('Successfully seeded ${categories.length} categories!');
    } catch (e) {
      print('Error seeding categories: $e');
      rethrow;
    }
  }

  /// Generate 10 mock categories
  List<CategoryModel> _getMockCategories() {
    final now = DateTime.now();

    return [
      CategoryModel(
        id: '', // Will be replaced with auto-generated ID
        name: 'Electronics',
        description: 'Latest gadgets, smartphones, laptops, and tech accessories',
        itemCount: 150,
        icon: '📱',
        imageUrl: 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=400',
        isFeatured: true,
        isNew: false,
        displayOrder: 1,
        createdAt: now,
        updatedAt: now,
      ),
      CategoryModel(
        id: '', // Will be replaced with auto-generated ID
        name: 'Fashion',
        description: 'Trendy clothing, shoes, and accessories for men and women',
        itemCount: 320,
        icon: '👗',
        imageUrl: 'https://images.unsplash.com/photo-1445205170230-053b83016050?w=400',
        isFeatured: true,
        isNew: false,
        displayOrder: 2,
        createdAt: now,
        updatedAt: now,
      ),
      CategoryModel(
        id: '', // Will be replaced with auto-generated ID
        name: 'Home & Living',
        description: 'Furniture, decor, kitchen essentials, and home improvement',
        itemCount: 200,
        icon: '🏠',
        imageUrl: 'https://images.unsplash.com/photo-1484101403633-562f891dc89a?w=400',
        isFeatured: false,
        isNew: false,
        displayOrder: 3,
        createdAt: now,
        updatedAt: now,
      ),
      CategoryModel(
        id: '', // Will be replaced with auto-generated ID
        name: 'Beauty & Personal Care',
        description: 'Skincare, makeup, fragrances, and grooming products',
        itemCount: 180,
        icon: '💄',
        imageUrl: 'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=400',
        isFeatured: true,
        isNew: false,
        displayOrder: 4,
        createdAt: now,
        updatedAt: now,
      ),
      CategoryModel(
        id: '', // Will be replaced with auto-generated ID
        name: 'Sports & Outdoors',
        description: 'Fitness equipment, sportswear, and outdoor adventure gear',
        itemCount: 140,
        icon: '⚽',
        imageUrl: 'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=400',
        isFeatured: false,
        isNew: true,
        displayOrder: 5,
        createdAt: now,
        updatedAt: now,
      ),
      CategoryModel(
        id: '', // Will be replaced with auto-generated ID
        name: 'Books & Media',
        description: 'Books, magazines, music, movies, and educational content',
        itemCount: 250,
        icon: '📚',
        imageUrl: 'https://images.unsplash.com/photo-1495446815901-a7297e633e8d?w=400',
        isFeatured: false,
        isNew: false,
        displayOrder: 6,
        createdAt: now,
        updatedAt: now,
      ),
      CategoryModel(
        id: '', // Will be replaced with auto-generated ID
        name: 'Toys & Games',
        description: 'Fun toys, board games, puzzles, and entertainment for all ages',
        itemCount: 190,
        icon: '🎮',
        imageUrl: 'https://images.unsplash.com/photo-1515488764276-beab7607c1e6?w=400',
        isFeatured: false,
        isNew: true,
        displayOrder: 7,
        createdAt: now,
        updatedAt: now,
      ),
      CategoryModel(
        id: '', // Will be replaced with auto-generated ID
        name: 'Automotive',
        description: 'Car accessories, parts, tools, and maintenance products',
        itemCount: 120,
        icon: '🚗',
        imageUrl: 'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?w=400',
        isFeatured: false,
        isNew: false,
        displayOrder: 8,
        createdAt: now,
        updatedAt: now,
      ),
      CategoryModel(
        id: '', // Will be replaced with auto-generated ID
        name: 'Food & Beverages',
        description: 'Gourmet foods, snacks, beverages, and specialty ingredients',
        itemCount: 280,
        icon: '🍕',
        imageUrl: 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400',
        isFeatured: true,
        isNew: false,
        displayOrder: 9,
        createdAt: now,
        updatedAt: now,
      ),
      CategoryModel(
        id: '', // Will be replaced with auto-generated ID
        name: 'Pet Supplies',
        description: 'Food, toys, accessories, and care products for your pets',
        itemCount: 160,
        icon: '🐾',
        imageUrl: 'https://images.unsplash.com/photo-1450778869180-41d0601e046e?w=400',
        isFeatured: false,
        isNew: true,
        displayOrder: 10,
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }
}

/// Standalone function to run the seed script
/// Call this from your main.dart or a separate script
Future<void> runCategorySeed() async {
  final seeder = SeedCategories();
  await seeder.seedCategories();
}
