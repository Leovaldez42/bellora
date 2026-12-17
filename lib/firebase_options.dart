import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static const googleServerClientId =
      "365265548195-69ogo2o1ri1pp2mgd58uio7dah4m5ale.apps.googleusercontent.com";

  static FirebaseOptions get currentPlatform {
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      _ => throw UnsupportedError('Firebase is set up for iPhone and Android.'),
    };
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyB06LXqiPWeMg7Md-qz0NcAJcMek7lSa34",
    appId: "1:365265548195:android:a7eaa2da48463d3cc76016",
    messagingSenderId: "365265548195",
    projectId: "bellora-match",
    storageBucket: "bellora-match.firebasestorage.app",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyC4nNv8o1qsXncwrGT2SWEoPd8qw2nOD38",
    appId: "1:365265548195:ios:dc72792199fe2f81c76016",
    messagingSenderId: "365265548195",
    projectId: "bellora-match",
    storageBucket: "bellora-match.firebasestorage.app",
    iosBundleId: "app.thinkbrew.bellora",
    iosClientId: "365265548195-4082cgp28d9s3bf6o1is52lkenbn17su.apps.googleusercontent.com",
  );
}
