import 'package:bellora/app.dart';
import 'package:bellora/auth/google_account.dart';
import 'package:bellora/firebase_options.dart';
import 'package:bellora/state/app_controller.dart';
import 'package:bellora/storage/local_store.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await prepareGoogleSignIn();
  }
  final controller = AppController(LocalStore());
  runApp(BelloraApp(controller: controller));
  await controller.load();
}
