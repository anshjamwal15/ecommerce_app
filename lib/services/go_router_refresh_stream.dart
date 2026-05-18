import 'dart:async';

import 'package:flutter/foundation.dart';

/// Drives GoRouter redirects when [stream] emits (e.g. Firebase auth sessions).
final class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
