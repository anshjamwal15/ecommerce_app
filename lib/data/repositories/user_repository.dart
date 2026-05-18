import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'repository_constants.dart';

class UserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get user profile
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection(RepositoryConstants.collection('users')).doc(userId).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user profile: $e');
    }
  }

  // Get user profile stream
  Stream<UserModel?> getUserProfileStream(String userId) {
    return _firestore
        .collection(RepositoryConstants.collection('users'))
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  // Create user profile
  Future<void> createUserProfile(UserModel user) async {
    try {
      await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(user.uid)
          .set(user.toFirestore());
    } catch (e) {
      throw Exception('Failed to create user profile: $e');
    }
  }

  // Update user profile
  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = Timestamp.now();
      await _firestore.collection(RepositoryConstants.collection('users')).doc(userId).update(data);
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }

  // Delete user profile
  Future<void> deleteUserProfile(String userId) async {
    try {
      await _firestore.collection(RepositoryConstants.collection('users')).doc(userId).delete();
    } catch (e) {
      throw Exception('Failed to delete user profile: $e');
    }
  }

  // Update display name
  Future<void> updateDisplayName(String userId, String displayName) async {
    await updateUserProfile(userId, {'displayName': displayName});
  }

  // Update phone number
  Future<void> updatePhoneNumber(String userId, String phoneNumber) async {
    await updateUserProfile(userId, {'phoneNumber': phoneNumber});
  }

  // Update photo URL
  Future<void> updatePhotoURL(String userId, String photoURL) async {
    await updateUserProfile(userId, {'photoURL': photoURL});
  }

  // Update premium membership status
  Future<void> updatePremiumStatus(String userId, bool isPremium) async {
    await updateUserProfile(userId, {'isPremiumMember': isPremium});
  }
}
