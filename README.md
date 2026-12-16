# Bellora

Android member app for Bellora: curated introductions, no swiping. This folder is a local preview. It does not create an account, talk to a server, or take payment.

## Run

```bash
cd ~/dev/bellora
flutter pub get
flutter run
```

Use an Android device or emulator. `flutter devices` lists what this machine can see.

The Android build uses Gradle 9.5, which cannot run on Java 27. On this Mac, Flutter is pointed at Homebrew OpenJDK 21:

```bash
flutter config --jdk-dir=/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home
```

## What you can walk through

- Welcome, founder note (portrait and words still to come), and why personal questions are asked
- Sign-up shells for email code and Google. Nothing is sent
- Age and consent checkboxes. Under 18 clears what was entered on this phone
- The 39-question application, rendered from `assets/questionnaire/v1.json`, with a draft kept on the phone
- Home, Chats, and Profile. Introductions and chats are empty on purpose

Appearance can follow the phone, or be set to light or dark.

Fonts are Playfair Display and DM Sans, bundled under `assets/fonts/` (SIL Open Font License). The app does not download them at runtime.
