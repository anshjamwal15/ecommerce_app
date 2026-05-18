import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/address_model.dart';
import 'repository_constants.dart';

class AddressRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get shipping addresses
  Future<List<AddressModel>> getShippingAddresses(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('addresses')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => AddressModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get shipping addresses: $e');
    }
  }

  // Get shipping addresses stream
  Stream<List<AddressModel>> getShippingAddressesStream(String userId) {
    return _firestore
        .collection(RepositoryConstants.collection('users'))
        .doc(userId)
        .collection('addresses')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => AddressModel.fromFirestore(doc)).toList());
  }

  // Add shipping address
  Future<String> addShippingAddress(String userId, AddressModel address) async {
    try {
      // If this is set as default, unset other defaults
      if (address.isDefault) {
        await _unsetAllDefaults(userId);
      }

      final docRef = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('addresses')
          .add(address.toFirestore());

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add shipping address: $e');
    }
  }

  // Update shipping address
  Future<void> updateShippingAddress({
    required String userId,
    required String addressId,
    required Map<String, dynamic> data,
  }) async {
    try {
      // If setting as default, unset other defaults
      if (data['isDefault'] == true) {
        await _unsetAllDefaults(userId);
      }

      data['updatedAt'] = Timestamp.now();
      await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('addresses')
          .doc(addressId)
          .update(data);
    } catch (e) {
      throw Exception('Failed to update shipping address: $e');
    }
  }

  // Delete shipping address
  Future<void> deleteShippingAddress(String userId, String addressId) async {
    try {
      await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('addresses')
          .doc(addressId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete shipping address: $e');
    }
  }

  // Set default address
  Future<void> setDefaultAddress(String userId, String addressId) async {
    try {
      // Unset all defaults first
      await _unsetAllDefaults(userId);

      // Set the new default
      await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('addresses')
          .doc(addressId)
          .update({
        'isDefault': true,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to set default address: $e');
    }
  }

  // Get default address
  Future<AddressModel?> getDefaultAddress(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('addresses')
          .where('isDefault', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return AddressModel.fromFirestore(snapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get default address: $e');
    }
  }

  // Get address by ID
  Future<AddressModel?> getAddressById(String userId, String addressId) async {
    try {
      final doc = await _firestore
          .collection(RepositoryConstants.collection('users'))
          .doc(userId)
          .collection('addresses')
          .doc(addressId)
          .get();

      if (doc.exists) {
        return AddressModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get address: $e');
    }
  }

  // Private helper to unset all defaults
  Future<void> _unsetAllDefaults(String userId) async {
    final snapshot = await _firestore
        .collection(RepositoryConstants.collection('users'))
        .doc(userId)
        .collection('addresses')
        .where('isDefault', isEqualTo: true)
        .get();

    final batch = _firestore.batch();
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'isDefault': false});
    }
    await batch.commit();
  }
}
