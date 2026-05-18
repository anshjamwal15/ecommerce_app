import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/core/core.dart';

/// Generic Firestore CRUD service
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get collection reference
  CollectionReference collection(String path) {
    return _firestore.collection(path);
  }

  /// Create document with auto-generated ID
  Future<String> create(String collectionPath, Map<String, dynamic> data) async {
    try {
      final docRef = await _firestore.collection(collectionPath).add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      throw ServerException('Failed to create document: ${e.toString()}');
    }
  }

  /// Create or update document with specific ID
  Future<void> set(
    String collectionPath,
    String docId,
    Map<String, dynamic> data, {
    bool merge = false,
  }) async {
    try {
      await _firestore.collection(collectionPath).doc(docId).set(
        {
          ...data,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: merge),
      );
    } catch (e) {
      throw ServerException('Failed to set document: ${e.toString()}');
    }
  }

  /// Update document
  Future<void> update(
    String collectionPath,
    String docId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore.collection(collectionPath).doc(docId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw ServerException('Failed to update document: ${e.toString()}');
    }
  }

  /// Delete document
  Future<void> delete(String collectionPath, String docId) async {
    try {
      await _firestore.collection(collectionPath).doc(docId).delete();
    } catch (e) {
      throw ServerException('Failed to delete document: ${e.toString()}');
    }
  }

  /// Get single document
  Future<Map<String, dynamic>?> getDoc(
    String collectionPath,
    String docId,
  ) async {
    try {
      final doc = await _firestore.collection(collectionPath).doc(docId).get();
      if (!doc.exists) return null;
      return {'id': doc.id, ...doc.data() as Map<String, dynamic>};
    } catch (e) {
      throw ServerException('Failed to get document: ${e.toString()}');
    }
  }

  /// Get all documents in collection
  Future<List<Map<String, dynamic>>> getAll(String collectionPath) async {
    try {
      final snapshot = await _firestore.collection(collectionPath).get();
      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      throw ServerException('Failed to get documents: ${e.toString()}');
    }
  }

  /// Query documents with conditions
  Future<List<Map<String, dynamic>>> query(
    String collectionPath, {
    List<QueryCondition>? conditions,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) async {
    try {
      Query query = _firestore.collection(collectionPath);

      // Apply conditions
      if (conditions != null) {
        for (final condition in conditions) {
          query = query.where(
            condition.field,
            isEqualTo: condition.isEqualTo,
            isNotEqualTo: condition.isNotEqualTo,
            isLessThan: condition.isLessThan,
            isLessThanOrEqualTo: condition.isLessThanOrEqualTo,
            isGreaterThan: condition.isGreaterThan,
            isGreaterThanOrEqualTo: condition.isGreaterThanOrEqualTo,
            arrayContains: condition.arrayContains,
            arrayContainsAny: condition.arrayContainsAny,
            whereIn: condition.whereIn,
            whereNotIn: condition.whereNotIn,
            isNull: condition.isNull,
          );
        }
      }

      // Apply ordering
      if (orderBy != null) {
        query = query.orderBy(orderBy, descending: descending);
      }

      // Apply limit
      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      throw ServerException('Failed to query documents: ${e.toString()}');
    }
  }

  /// Stream single document
  Stream<Map<String, dynamic>?> streamDoc(
    String collectionPath,
    String docId,
  ) {
    return _firestore.collection(collectionPath).doc(docId).snapshots().map(
      (doc) {
        if (!doc.exists) return null;
        return {'id': doc.id, ...doc.data() as Map<String, dynamic>};
      },
    );
  }

  /// Stream collection
  Stream<List<Map<String, dynamic>>> streamCollection(
    String collectionPath, {
    String? orderBy,
    bool descending = false,
    int? limit,
  }) {
    Query query = _firestore.collection(collectionPath);

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
              .toList(),
        );
  }

  /// Batch write operations
  Future<void> batch(List<BatchOperation> operations) async {
    try {
      final batch = _firestore.batch();

      for (final operation in operations) {
        final docRef = _firestore
            .collection(operation.collectionPath)
            .doc(operation.docId);

        switch (operation.type) {
          case BatchOperationType.set:
            batch.set(docRef, operation.data!);
            break;
          case BatchOperationType.update:
            batch.update(docRef, operation.data!);
            break;
          case BatchOperationType.delete:
            batch.delete(docRef);
            break;
        }
      }

      await batch.commit();
    } catch (e) {
      throw ServerException('Failed to execute batch: ${e.toString()}');
    }
  }
}

/// Query condition helper class
class QueryCondition {
  final String field;
  final dynamic isEqualTo;
  final dynamic isNotEqualTo;
  final dynamic isLessThan;
  final dynamic isLessThanOrEqualTo;
  final dynamic isGreaterThan;
  final dynamic isGreaterThanOrEqualTo;
  final dynamic arrayContains;
  final List<dynamic>? arrayContainsAny;
  final List<dynamic>? whereIn;
  final List<dynamic>? whereNotIn;
  final bool? isNull;

  QueryCondition({
    required this.field,
    this.isEqualTo,
    this.isNotEqualTo,
    this.isLessThan,
    this.isLessThanOrEqualTo,
    this.isGreaterThan,
    this.isGreaterThanOrEqualTo,
    this.arrayContains,
    this.arrayContainsAny,
    this.whereIn,
    this.whereNotIn,
    this.isNull,
  });
}

/// Batch operation helper class
class BatchOperation {
  final String collectionPath;
  final String docId;
  final BatchOperationType type;
  final Map<String, dynamic>? data;

  BatchOperation({
    required this.collectionPath,
    required this.docId,
    required this.type,
    this.data,
  });
}

enum BatchOperationType { set, update, delete }
