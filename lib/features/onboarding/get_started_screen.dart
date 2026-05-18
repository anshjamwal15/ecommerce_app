import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/local_storage_service.dart';

/// Get Started screen shown only once for new users
class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  Future<void> _handleGetStarted(BuildContext context) async {
    // Mark user as not new
    await LocalStorageService.markUserAsNotNew();
    
    // Navigate to home
    if (context.mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Stack(
          children: [
            // Fashion Images Collage - Full Screen
            SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: Image.asset(
                'assets/images/get-started.jpeg',
                fit: BoxFit.cover,
              ),
            ),
            
            // Content Section with Rounded Top Corners
            Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: 0.4, // 40% of screen height
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(),
                        
                        // Title
                        Text(
                          'Discover Luxury Like\nNever Before',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: scheme.onSurface,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Description
                        Text(
                          'Discover luxury fashion and iconic\ndesigner brands.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: scheme.onSurfaceVariant,
                            height: 1.5,
                            letterSpacing: 1,
                          ),
                        ),
                        
                        const Spacer(),
                        
                        // Get Started Button
                        Container(
                          width: double.infinity,
                          height: 60,
                          decoration: BoxDecoration(
                            color: scheme.inverseSurface,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _handleGetStarted(context),
                              borderRadius: BorderRadius.circular(30),
                              child: Stack(
                                children: [
                                  // Centered Text
                                  Center(
                                    child: Text(
                                      'Get Started',
                                      style: TextStyle(
                                        color: scheme.onInverseSurface,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  // Arrow Icon at Right End
                                  Positioned(
                                    right: 8,
                                    top: 0,
                                    bottom: 0,
                                    child: Center(
                                      child: Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: scheme.surface,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.arrow_forward_ios_outlined,
                                          color: scheme.onSurface,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
