import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firebase_auth_service.dart';

/// Provider for AuthService
/// Using MockAuthService by default - switch to FirebaseAuthService when Firebase is configured
final authServiceProvider = Provider<AuthService>((ref) {
  // return MockAuthService();
  // To use Firebase, uncomment below and comment above:
  return FirebaseAuthService();
});

/// Provider for current user stream
final userStreamProvider = StreamProvider<UserModel?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.userStream;
});

/// Provider for current user (synchronous)
final currentUserProvider = Provider<UserModel?>((ref) {
  // Watch the async value from the stream
  final asyncUser = ref.watch(userStreamProvider);
  return asyncUser.value;
});

/// Provider for authentication state
final isAuthenticatedProvider = Provider<bool>((ref) {
  final asyncUser = ref.watch(userStreamProvider);
  return asyncUser.value != null;
});
