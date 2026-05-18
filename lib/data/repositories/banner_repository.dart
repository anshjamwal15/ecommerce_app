import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/banner_model.dart';
import 'repository_constants.dart';

class BannerRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get active banners
  Future<List<BannerModel>> getActiveBanners() async {
    try {
      final now = Timestamp.now();
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('banners'))
          .where('isActive', isEqualTo: true)
          .where('validFrom', isLessThanOrEqualTo: now)
          .where('validUntil', isGreaterThanOrEqualTo: now)
          .orderBy('validFrom')
          .orderBy('displayOrder')
          .get();

      return snapshot.docs
          .map((doc) => BannerModel.fromFirestore(doc))
          .where((banner) => banner.isValid)
          .toList();
    } catch (e) {
      throw Exception('Failed to get active banners: $e');
    }
  }

  // Get active banners stream
  Stream<List<BannerModel>> getActiveBannersStream() {
    final now = Timestamp.now();
    return _firestore
        .collection(RepositoryConstants.collection('banners'))
        .where('isActive', isEqualTo: true)
        .where('validFrom', isLessThanOrEqualTo: now)
        .where('validUntil', isGreaterThanOrEqualTo: now)
        .orderBy('validFrom')
        .orderBy('displayOrder')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BannerModel.fromFirestore(doc))
            .where((banner) => banner.isValid)
            .toList());
  }

  // Get all banners (for admin)
  Future<List<BannerModel>> getAllBanners() async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('banners'))
          .orderBy('displayOrder')
          .get();

      return snapshot.docs.map((doc) => BannerModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get all banners: $e');
    }
  }

  // Get banner by ID
  Future<BannerModel?> getBannerById(String bannerId) async {
    try {
      final doc = await _firestore.collection(RepositoryConstants.collection('banners')).doc(bannerId).get();
      if (doc.exists) {
        return BannerModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get banner: $e');
    }
  }
}
