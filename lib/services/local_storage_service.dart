import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing local storage
class LocalStorageService {
  static const String _isNewUserKey = 'isNewUser';
  static const String _recentProductIdsJsonKey =
      'recently_viewed_product_ids_json';
  static const String _authSessionUserIdKey = 'auth_session_user_id';
  static const String _authSessionUpdatedAtMsKey = 'auth_session_updated_at_ms';

  /// Max persisted recently viewed Fake Store ids.
  static const int maxRecentlyViewed = 18;

  /// Check if user is new (first time opening the app after login)
  static Future<bool> isNewUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isNewUserKey) ?? true;
  }

  /// Mark user as not new (has seen the get-started screen)
  static Future<void> markUserAsNotNew() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isNewUserKey, false);
  }

  /// Reset user status (for testing purposes)
  static Future<void> resetUserStatus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_isNewUserKey);
  }

  /// Records that a Firebase-authenticated session is active (uid + last touch time).
  static Future<void> saveAuthSessionMarker(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_authSessionUserIdKey, userId);
    await prefs.setInt(
      _authSessionUpdatedAtMsKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  static Future<void> clearAuthSessionMarker() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_authSessionUserIdKey);
    await prefs.remove(_authSessionUpdatedAtMsKey);
  }

  static Future<List<String>> getRecentlyViewedProductIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_recentProductIdsJsonKey);
    if (raw == null || raw.trim().isEmpty) return [];

    try {
      final decoded = json.decode(raw) as List<dynamic>;
      return decoded.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
    } catch (_) {
      return [];
    }
  }

  /// Move [productId] to the front if present.
  static Future<void> addRecentlyViewedProductId(String productId) async {
    final trimmed = productId.trim();
    if (trimmed.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final current = await getRecentlyViewedProductIds();

    current.removeWhere((id) => id == trimmed);
    current.insert(0, trimmed);

    final capped =
        current.length <= maxRecentlyViewed ? current : current.sublist(0, maxRecentlyViewed);
    await prefs.setString(_recentProductIdsJsonKey, json.encode(capped));
  }
}
