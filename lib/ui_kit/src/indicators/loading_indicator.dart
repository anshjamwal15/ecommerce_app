import 'package:flutter/material.dart';
import 'package:ecommerce_app/core/core.dart';

/// Consistent loading indicator
class LoadingIndicator extends StatelessWidget {
  final String? message;
  final double? size;

  const LoadingIndicator({
    super.key,
    this.message,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return AppLoader(
      size: size,
      message: message,
    );
  }
}
