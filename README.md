# Bellora

Member app for Bellora: a waitlist for curated introductions, with no swiping and no ads.

Sign in with Google. Submitting an application writes it to Firestore at `applications/{uid}` in the `bellora-match` project, including one photo for the team. Email codes are not sent yet, so that path is hidden. The app does not take payment.

## Run

```bash
cd ~/dev/bellora
flutter pub get
flutter run
```

`flutter devices` lists phones and simulators. Google sign-in on the iOS 18.4 simulator can fail in Safari; 18.2 works.

The Android build uses Gradle 9.5, which cannot run on Java 27. On this Mac, Flutter is pointed at Homebrew OpenJDK 21:

```bash
flutter config --jdk-dir=/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home
```

Android config is `android/app/google-services.json`. iOS config is `ios/Runner/GoogleService-Info.plist`. Both stay on this machine and are left out of git, so a fresh clone needs its own copies. The application id on Android and the bundle id on iPhone are `app.thinkbrew.bellora`. The version is 0.1.1 (version code 2).

## What you can walk through

- Welcome, a founder note that is still a placeholder, and why personal questions are asked
- Sign up with Google, then age and consent. Under 18 clears what was entered
- The 35-question application from `assets/questionnaire/v1.json`, then one required photo taken with the front camera for the team
- Home, which introduces the waitlist. Chats stay closed until introductions start. Removed questions are kept in `docs/archived-questions.md`
- Settings: appearance, sign out, and delete account. Signing out clears the application on that phone

Appearance can follow the phone, or be set to light or dark.

Fonts are Playfair Display and DM Sans, bundled under `assets/fonts/` (SIL Open Font License). The app does not download them at runtime.

The founder note is from Gaurav. Questions and complaints go to Gaurav Sharma at thinkbrewin@gmail.com.
