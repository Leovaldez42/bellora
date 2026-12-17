import 'package:bellora/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAccount {
  const GoogleAccount({required this.uid, required this.email});

  final String uid;
  final String? email;
}

bool _googleReady = false;

Future<void> prepareGoogleSignIn() async {
  if (_googleReady) return;
  await GoogleSignIn.instance.initialize(
    serverClientId: DefaultFirebaseOptions.googleServerClientId,
  );
  _googleReady = true;
}

Future<GoogleAccount?> signInWithGoogle() async {
  if (Firebase.apps.isEmpty) {
    throw StateError('Firebase is not ready on this device.');
  }
  await prepareGoogleSignIn();
  final GoogleSignInAccount account;
  try {
    account = await GoogleSignIn.instance.authenticate();
  } on GoogleSignInException catch (error) {
    if (error.code == GoogleSignInExceptionCode.canceled) return null;
    debugPrint(
      'Google sign-in failed: ${error.code.name} ${error.description ?? ''}',
    );
    rethrow;
  }
  final idToken = account.authentication.idToken;
  if (idToken == null || idToken.isEmpty) {
    throw StateError('Google did not return a sign-in token.');
  }
  final credential = GoogleAuthProvider.credential(idToken: idToken);
  final user = (await FirebaseAuth.instance.signInWithCredential(credential))
      .user;
  if (user == null) {
    throw StateError('Google did not return an account.');
  }
  final email = user.email ?? account.email;
  return GoogleAccount(uid: user.uid, email: email.isEmpty ? null : email);
}

/// A sentence for the screen when Google sign-in does not finish.
String googleSignInFailure(Object error) {
  if (error is GoogleSignInException) {
    return switch (error.code) {
      GoogleSignInExceptionCode.canceled ||
      GoogleSignInExceptionCode.interrupted =>
        'Google sign-in was closed. Try again.',
      GoogleSignInExceptionCode.uiUnavailable =>
        'Google sign-in could not open. Try again.',
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError =>
        'Google sign-in is not set up on this phone.',
      _ => 'Google sign-in did not finish. Try again.',
    };
  }
  if (error is StateError && error.message.isNotEmpty) return error.message;
  return 'Google sign-in did not finish. Try again.';
}

/// Google and setup failures, or null when the error is something else.
String? googleSignInFailureOrNull(Object error) {
  if (error is GoogleSignInException || error is StateError) {
    return googleSignInFailure(error);
  }
  return null;
}

Future<void> signOutGoogle() async {
  if (Firebase.apps.isEmpty) return;
  await FirebaseAuth.instance.signOut();
  if (!_googleReady) return;
  await GoogleSignIn.instance.signOut();
}
