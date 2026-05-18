import 'package:flutter/foundation.dart';
import 'app_exception.dart';

/// Global error handler utility
class ErrorHandler {
  ErrorHandler._();

  /// Handles and logs errors
  static String handle(dynamic error) {
    if (kDebugMode) {
      print('Error: $error');
    }

    if (error is AppException) {
      return error.message;
    }

    // Handle common error types
    if (error.toString().contains('SocketException')) {
      return 'No internet connection';
    }

    if (error.toString().contains('TimeoutException')) {
      return 'Request timeout. Please try again';
    }

    if (error.toString().contains('FormatException')) {
      return 'Invalid data format';
    }

    return 'An unexpected error occurred';
  }

  /// Logs error for debugging
  static void log(dynamic error, {StackTrace? stackTrace}) {
    if (kDebugMode) {
      print('=== ERROR ===');
      print(error);
      if (stackTrace != null) {
        print('=== STACK TRACE ===');
        print(stackTrace);
      }
      print('=============');
    }
  }
}
