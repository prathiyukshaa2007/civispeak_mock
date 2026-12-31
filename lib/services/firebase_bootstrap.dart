import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static bool _isInitialized = false;

  /// Returns true when Firebase initialized against a live project.
  static bool get isInitialized => _isInitialized;

  /// Safely initializes Firebase if valid credentials are configured.
  ///
  /// When placeholder credentials are still present, initialization is skipped
  /// so the app continues operating in local demo mode without crashing.
  static Future<bool> initialize() async {
    if (_isInitialized) return true;
    if (!DefaultFirebaseOptions.isConfigured) {
      debugPrint(
        'FirebaseBootstrap: placeholder options detected; running in local mode.',
      );
      return false;
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _isInitialized = true;
      return true;
    } catch (error) {
      debugPrint('FirebaseBootstrap: initialization skipped ($error).');
      return false;
    }
  }
}
