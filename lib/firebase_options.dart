import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDUIU4COLxay1CQrwraOEuBv5QWnLuJTa4',
    appId: '1:464607355136:android:e1a64d46a967d4d49653e5',
    messagingSenderId: '464607355136',
    projectId: 'chicky-todoapp',
    storageBucket: 'chicky-todoapp.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDUIU4COLxay1CQrwraOEuBv5QWnLuJTa4',
    appId: '1:464607355136:web:e1a64d46a967d4d49653e5',
    messagingSenderId: '464607355136',
    projectId: 'chicky-todoapp',
    authDomain: 'chicky-todoapp.firebaseapp.com',
    storageBucket: 'chicky-todoapp.firebasestorage.app',
  );
}
