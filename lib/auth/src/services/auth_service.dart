import '../models/user_model.dart';

/// Abstract authentication service interface
abstract class AuthService {
  /// Stream of current user
  Stream<UserModel?> get userStream;

  /// Get current user
  UserModel? get currentUser;

  /// Sign in with email and password
  Future<UserModel> signInWithEmail(String email, String password);

  /// Sign up with email and password
  Future<UserModel> signUpWithEmail(String email, String password);

  /// Sign out
  Future<void> signOut();

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email);

  /// Update user profile
  Future<void> updateProfile({String? displayName, String? photoUrl});

  /// Delete user account
  Future<void> deleteAccount();

  /// Check if user is authenticated
  bool get isAuthenticated;
}
