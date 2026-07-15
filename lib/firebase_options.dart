// Firebase configuration for the Niyyah app.
//
// Derived from android/app/google-services.json (project `niyyah-a5e29`).
// Only Android is configured here — to add iOS/web/macOS, run
// `flutterfire configure` with access to the Firebase project, or paste the
// values from the respective GoogleService-Info.plist / web config.
//
// NOTE: `databaseURL` is the Realtime Database endpoint. The default below
// assumes the US `firebaseio.com` instance named `<project>-default-rtdb`.
// If your database lives in another region (e.g. europe-west1, asia-southeast1)
// its URL ends in `.firebasedatabase.app` — update [databaseUrl] accordingly.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Convenience constant for the Realtime Database root URL.
/// The database lives in the asia-southeast1 region (not the US default).
const String databaseUrl =
    'https://niyyah-a5e29-default-rtdb.asia-southeast1.firebasedatabase.app';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Web is not configured. Run flutterfire configure to add it.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'iOS is not configured. Add GoogleService-Info.plist and run '
          'flutterfire configure.',
        );
      default:
        throw UnsupportedError(
          'Firebase is only configured for Android in this project.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAeVyPJCfHKjGK3nqLP6kRW_AX_tD6zG1Q',
    appId: '1:550431939766:android:3010c56cf1e982fe215a17',
    messagingSenderId: '550431939766',
    projectId: 'niyyah-a5e29',
    storageBucket: 'niyyah-a5e29.firebasestorage.app',
    databaseURL: databaseUrl,
  );
}
