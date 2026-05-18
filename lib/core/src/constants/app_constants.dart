/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Flutter Monorepo';
  static const String appVersion = '1.0.0';

  // API
  static const Duration apiTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Cache
  static const Duration cacheExpiry = Duration(hours: 24);

  // Animation
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
}
