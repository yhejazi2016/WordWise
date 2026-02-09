import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:app_links/app_links.dart';

class DeepLinkService {
  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  // Callback when deep link is received
  Function(Uri)? onLinkReceived;

  // Initialize deep link listening
  Future<void> init() async {
    // Handle links when app is already running
    _linkSubscription = _appLinks.uriLinkStream.listen((Uri uri) {
      _handleDeepLink(uri);
    }, onError: (err) {
      debugPrint('Deep link error: $err');
    });

    // Handle initial link if app was opened via deep link
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _handleDeepLink(initialUri);
      }
    } catch (e) {
      debugPrint('Error getting initial link: $e');
    }
  }

  // Handle incoming deep link
  void _handleDeepLink(Uri uri) {
    debugPrint('Deep link received: $uri');
    
    if (onLinkReceived != null) {
      onLinkReceived!(uri);
    }
  }

  // Dispose subscription
  void dispose() {
    _linkSubscription?.cancel();
  }
}
