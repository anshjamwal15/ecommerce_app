import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Reusable loading indicator widget
class AppLoader extends StatelessWidget {
  final double? size;
  final Color? color;
  final String? message;

  const AppLoader({
    super.key,
    this.size,
    this.color,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size ?? 40,
            height: size ?? 40,
            child: CircularProgressIndicator(
              color: color ?? AppColors.primary,
              strokeWidth: 3,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Full screen loader overlay
class AppLoaderOverlay extends StatelessWidget {
  final String? message;

  const AppLoaderOverlay({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: AppLoader(message: message),
    );
  }
}
