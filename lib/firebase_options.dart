// Hand-written in place of `flutterfire configure` (CLI login wasn't
// available). Android values come from android/app/google-services.json;
// iOS isn't configured yet (no GoogleService-Info.plist) since this
// machine can't build for iOS anyway.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for iOS yet.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCtZmVWtYPUCdPUf7PDlSVCPQ7GU4cYxbg',
    appId: '1:654974160691:android:1cf4dcd9988e2b8970b846',
    messagingSenderId: '654974160691',
    projectId: 'maintenance-application-6d5e5',
    storageBucket: 'maintenance-application-6d5e5.firebasestorage.app',
  );
}
