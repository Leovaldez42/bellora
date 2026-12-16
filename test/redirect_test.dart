import 'package:bellora/routing/redirect.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('signed-out visitors stay on the welcome flow', () {
    expect(
      belloraRedirect(
        ready: true,
        hasError: false,
        signedIn: false,
        openApplication: false,
        location: welcomePath,
        hasPendingEmail: false,
        hasPendingMethod: false,
      ),
      isNull,
    );
    expect(
      belloraRedirect(
        ready: true,
        hasError: false,
        signedIn: false,
        openApplication: false,
        location: homePath,
        hasPendingEmail: false,
        hasPendingMethod: false,
      ),
      welcomePath,
    );
  });

  test('a new consent opens the application', () {
    expect(
      belloraRedirect(
        ready: true,
        hasError: false,
        signedIn: true,
        openApplication: true,
        location: consentPath,
        hasPendingEmail: false,
        hasPendingMethod: false,
      ),
      applyPath,
    );
  });

  test('email code requires an address still in memory', () {
    expect(
      belloraRedirect(
        ready: true,
        hasError: false,
        signedIn: false,
        openApplication: false,
        location: emailCodePath,
        hasPendingEmail: false,
        hasPendingMethod: false,
      ),
      signUpPath,
    );
  });
}
