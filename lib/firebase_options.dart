import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Placeholder Firebase configuration for CiviSpeak.
///
/// Replace these values by running:
/// ```bash
/// dart pub global activate flutterfire_cli
/// flutterfire configure
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.windows => windows,
      _ => android,
    };
  }

  static bool get isConfigured {
    final options = currentPlatform;
    return !options.apiKey.startsWith('YOUR_') &&
        !options.projectId.startsWith('your-');
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: '1:000000000000:web:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'your-civispeak-project-id',
    authDomain: 'your-civispeak-project-id.firebaseapp.com',
    storageBucket: 'your-civispeak-project-id.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: '1:000000000000:android:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'your-civispeak-project-id',
    storageBucket: 'your-civispeak-project-id.appspot.com',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'YOUR_WINDOWS_API_KEY',
    appId: '1:000000000000:web:0000000000000000000001',
    messagingSenderId: '000000000000',
    projectId: 'your-civispeak-project-id',
    authDomain: 'your-civispeak-project-id.firebaseapp.com',
    storageBucket: 'your-civispeak-project-id.appspot.com',
  );
}
