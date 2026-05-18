import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';
import 'repository_constants.dart';

class CategoryRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all categories
  Future<List<CategoryModel>> getAllCategories() async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('categories'))
          .orderBy('displayOrder')
          .get();

      return snapshot.docs.map((doc) => CategoryModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get categories: $e');
    }
  }

  // Get all categories stream
  Stream<List<CategoryModel>> getAllCategoriesStream() {
    return _firestore
        .collection(RepositoryConstants.collection('categories'))
        .orderBy('displayOrder')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => CategoryModel.fromFirestore(doc)).toList());
  }

  // Get category by ID
  Future<CategoryModel?> getCategoryById(String categoryId) async {
    try {
      final doc = await _firestore.collection(RepositoryConstants.collection('categories')).doc(categoryId).get();
      if (doc.exists) {
        return CategoryModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get category: $e');
    }
  }

  // Get featured categories
  Future<List<CategoryModel>> getFeaturedCategories() async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('categories'))
          .where('isFeatured', isEqualTo: true)
          .orderBy('displayOrder')
          .get();

      return snapshot.docs.map((doc) => CategoryModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get featured categories: $e');
    }
  }

  // Get new categories
  Future<List<CategoryModel>> getNewCategories() async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('categories'))
          .where('isNew', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => CategoryModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get new categories: $e');
    }
  }
}
