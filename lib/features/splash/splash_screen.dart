import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../services/local_storage_service.dart';

/// Resolves onboarding vs catalog; [FirebaseAuth.currentUser] is reliable here because
/// `main()` awaits the first `authStateChanges` emission after Firebase init.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final user = FirebaseAuth.instance.currentUser;
    if (!mounted) return;
    if (user == null) {
      context.go('/login');
      return;
    }

    final isNew = await LocalStorageService.isNewUser();
    if (!mounted) return;
    context.go(isNew ? '/get-started' : '/home');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: Center(
        child: CircularProgressIndicator(color: scheme.primary),
      ),
    );
  }
}
