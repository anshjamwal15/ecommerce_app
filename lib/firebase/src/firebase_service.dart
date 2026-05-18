import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase initialization service
class FirebaseService {
  static bool _initialized = false;

  /// Initialize Firebase
  static Future<void> initialize() async {
    if (_initialized) {
      if (kDebugMode) {
        print('Firebase already initialized');
      }
      return;
    }

    try {
      await Firebase.initializeApp();
      _initialized = true;
      if (kDebugMode) {
        print('Firebase initialized successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Firebase initialization skipped (no config): $e');
        print('App will work with mock data');
      }
      // Don't rethrow - allow app to work without Firebase
      _initialized = false;
    }
  }

  /// Check if Firebase is initialized
  static bool get isInitialized => _initialized;
}
