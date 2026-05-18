import 'dart:async';
import 'package:ecommerce_app/core/core.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

/// Mock authentication service for testing without Firebase
class MockAuthService implements AuthService {
  UserModel? _currentUser;
  late final StreamController<UserModel?> _userController;

  MockAuthService() {
    // Create controller with initial null value
    _userController = StreamController<UserModel?>.broadcast();
    // Immediately add null to indicate no user is logged in
    _userController.add(null);
  }

  @override
  Stream<UserModel?> get userStream => _userController.stream;

  @override
  UserModel? get currentUser => _currentUser;

  @override
  bool get isAuthenticated => _currentUser != null;

  @override
  Future<UserModel> signInWithEmail(String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Simple validation
    if (!email.contains('@')) {
      throw AuthException('Invalid email format');
    }

    if (password.length < 6) {
      throw AuthException('Password must be at least 6 characters');
    }

    // Create mock user
    _currentUser = UserModel(
      id: 'mock_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      displayName: email.split('@')[0],
      createdAt: DateTime.now(),
    );

    _userController.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<UserModel> signUpWithEmail(String email, String password) async {
    // Same as sign in for mock
    return signInWithEmail(email, password);
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
    _userController.add(null);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    // Mock implementation - just succeed
  }

  @override
  Future<void> updateProfile({String? displayName, String? photoUrl}) async {
    if (_currentUser == null) {
      throw AuthException('No user signed in');
    }

    await Future.delayed(const Duration(milliseconds: 500));
    
    _currentUser = _currentUser!.copyWith(
      displayName: displayName ?? _currentUser!.displayName,
      photoUrl: photoUrl ?? _currentUser!.photoUrl,
    );

    _userController.add(_currentUser);
  }

  @override
  Future<void> deleteAccount() async {
    if (_currentUser == null) {
      throw AuthException('No user signed in');
    }

    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
    _userController.add(null);
  }

  void dispose() {
    _userController.close();
  }
}
