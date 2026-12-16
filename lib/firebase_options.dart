import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static const googleServerClientId = "365265548195-69ogo2o1ri1pp2mgd58uio7dah4m5ale.apps.googleusercontent.com";

  static FirebaseOptions get currentPlatform {
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      _ => throw UnsupportedError(
        'Firebase is set up for iPhone and Android.',
      ),
    };
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyB06LXqiPWeMg7Md-qz0NcAJcMek7lSa34",
    appId: "1:365265548195:android:73fc051a03cec013c76016",
    messagingSenderId: "365265548195",
    projectId: "bellora-match",
    storageBucket: "bellora-match.firebasestorage.app",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyC4nNv8o1qsXncwrGT2SWEoPd8qw2nOD38",
    appId: "1:365265548195:ios:ad361957589eedc0c76016",
    messagingSenderId: "365265548195",
    projectId: "bellora-match",
    storageBucket: "bellora-match.firebasestorage.app",
    iosBundleId: "app.bellora.bellora",
    iosClientId: "365265548195-44j97g2c6s4ktq6firt4bhldf916cqpc.apps.googleusercontent.com",
  );
}
