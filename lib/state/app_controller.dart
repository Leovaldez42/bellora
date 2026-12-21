import 'dart:async';
import 'dart:convert';

import 'package:bellora/auth/google_account.dart';
import 'package:bellora/config/questionnaire_config.dart';
import 'package:bellora/questionnaire/answers.dart';
import 'package:bellora/storage/application_store.dart';
import 'package:bellora/storage/local_store.dart';
import 'package:bellora/storage/photo_store.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AppController extends ChangeNotifier {
  AppController(this._store);

  final LocalStore _store;
  Timer? _draftTimer;

  bool ready = false;
  Object? loadError;
  ThemeMode themeMode = ThemeMode.system;
  LocalSession? session;
  Draft draft = Draft.empty;
  QuestionnaireConfig? config;
  String? pendingEmail;
  String? pendingMethod;
  String? pendingUid;

  bool get openApplication =>
      session != null && !draft.seenIntro && draft.answers.isEmpty;

  Future<void> load() async {
    try {
      final raw = await rootBundle.loadString('assets/questionnaire/v1.json');
      config = QuestionnaireConfig.parse(jsonDecode(raw));
      themeMode = await _store.readTheme();
      session = await _store.readSession();
      draft = await _store.readDraft();
      if (draft.version != config!.id) {
        draft = Draft.empty;
      }
      final cleaned = _withoutBlankAnswers(draft);
      if (cleaned.answers.length != draft.answers.length) {
        draft = cleaned;
        await _store.writeDraft(draft);
      }
      await _attachFirebaseUser();
      await restoreSubmittedApplication();
      loadError = null;
    } catch (error) {
      loadError = error;
    } finally {
      ready = true;
      notifyListeners();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    await _store.writeTheme(mode);
  }

  void beginEmail(String email) {
    pendingMethod = 'email';
    pendingEmail = email.trim();
    pendingUid = null;
  }

  void beginGoogle({required String uid, String? email}) {
    pendingMethod = 'google';
    pendingEmail = email;
    pendingUid = uid;
  }

  Future<void> attachGoogle({required String uid, String? email}) async {
    final current = session;
    session = LocalSession(
      method: 'google',
      email: email ?? current?.email,
      uid: uid,
      consentedAt: current?.consentedAt ?? DateTime.now(),
      answersConsent: current?.answersConsent ?? true,
      selfieConsent: current?.selfieConsent ?? false,
      notificationConsent: current?.notificationConsent ?? false,
      marketingConsent: current?.marketingConsent ?? false,
    );
    pendingEmail = null;
    pendingMethod = null;
    pendingUid = null;
    notifyListeners();
    await _store.writeSession(session);
    await restoreSubmittedApplication();
  }

  Future<void> completeConsent({
    required bool selfieConsent,
    required bool notificationConsent,
    required bool marketingConsent,
  }) async {
    session = LocalSession(
      method: pendingMethod ?? 'email',
      email: pendingEmail,
      uid: pendingUid,
      consentedAt: DateTime.now(),
      answersConsent: true,
      selfieConsent: selfieConsent,
      notificationConsent: notificationConsent,
      marketingConsent: marketingConsent,
    );
    pendingEmail = null;
    pendingMethod = null;
    pendingUid = null;
    notifyListeners();
    await _store.writeSession(session);
    await restoreSubmittedApplication();
  }

  Future<void> signOut() async {
    session = null;
    pendingEmail = null;
    pendingMethod = null;
    pendingUid = null;
    draft = Draft.empty;
    _draftTimer?.cancel();
    notifyListeners();
    await _store.writeSession(null);
    await _store.writeDraft(draft);
    await PhotoStore().deleteLocal();
    await signOutGoogle();
  }

  Future<void> deleteAccount() async {
    if (Firebase.apps.isNotEmpty) {
      final user = FirebaseAuth.instance.currentUser;
      final uid = user?.uid ?? session?.uid;
      if (uid != null) {
        await ApplicationStore().delete(uid);
      }
      if (user != null) {
        await user.delete();
      }
    }
    session = null;
    pendingEmail = null;
    pendingMethod = null;
    pendingUid = null;
    draft = Draft.empty;
    _draftTimer?.cancel();
    notifyListeners();
    await _store.writeSession(null);
    await _store.writeDraft(draft);
    await PhotoStore().deleteLocal();
    try {
      await signOutGoogle();
    } catch (_) {}
  }

  Future<void> clearForUnderage() async {
    session = null;
    pendingEmail = null;
    pendingMethod = null;
    pendingUid = null;
    draft = Draft.empty;
    _draftTimer?.cancel();
    notifyListeners();
    await _store.writeSession(null);
    await _store.writeDraft(draft);
    await PhotoStore().deleteLocal();
    try {
      await signOutGoogle();
    } catch (_) {}
  }

  Future<void> savePhoto(String sourcePath) async {
    final path = await PhotoStore().saveCopy(sourcePath);
    draft = draft.copy(
      photoPath: path,
      updatedAt: DateTime.now(),
      clearSubmitted: true,
    );
    notifyListeners();
    await flush();
  }

  Future<void> submitApplication() async {
    final uid = session?.uid;
    if (uid == null) {
      throw StateError('Sign in with Google before submitting.');
    }
    final photo = await PhotoStore().readBytes(draft.photoPath);
    if (photo == null || photo.isEmpty) {
      throw StateError('Add a photo before submitting.');
    }
    if (photo.length > applicationPhotoMaxBytes) {
      throw StateError('Choose a smaller photo.');
    }
    await ApplicationStore().save(
      uid: uid,
      email: session?.email,
      version: draft.version,
      answers: draft.answers,
      photo: photo,
    );
    draft = draft.copy(submittedAt: DateTime.now());
    notifyListeners();
    await flush();
  }

  Future<void> _attachFirebaseUser() async {
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    final current = session;
    if (user == null || current == null || current.method != 'google') return;
    final email = user.email ?? current.email;
    session = LocalSession(
      method: current.method,
      email: email != null && email.isNotEmpty ? email : null,
      uid: user.uid,
      consentedAt: current.consentedAt,
      answersConsent: current.answersConsent,
      selfieConsent: current.selfieConsent,
      notificationConsent: current.notificationConsent,
      marketingConsent: current.marketingConsent,
    );
    await _store.writeSession(session);
  }

  Future<void> restoreSubmittedApplication() async {
    final uid = session?.uid;
    if (uid == null || uid.isEmpty) return;
    final localInProgress =
        draftHasContent(draft.answers) && draft.submittedAt == null;
    if (localInProgress) return;
    final alreadySubmitted =
        draft.submittedAt != null && draftHasContent(draft.answers);
    if (alreadySubmitted && await PhotoStore().exists(draft.photoPath)) {
      return;
    }
    try {
      final remote = await ApplicationStore().read(uid);
      if (remote == null) return;
      var photoPath = draft.photoPath;
      final photo = remote.photo;
      if (photo != null && photo.isNotEmpty) {
        photoPath = await PhotoStore().saveBytes(photo);
      }
      draft = Draft(
        version: remote.version,
        seenIntro: true,
        updatedAt: remote.submittedAt,
        submittedAt: remote.submittedAt ?? DateTime.now(),
        answers: remote.answers,
        photoPath: photoPath,
      );
      notifyListeners();
      await flush();
    } catch (_) {
      // Keep the local draft if the submitted application cannot be read.
    }
  }

  void saveAnswer(String id, Map<String, dynamic> value) {
    final answers = Map<String, dynamic>.from(draft.answers);
    if (answerHasContent(value)) {
      answers[id] = value;
    } else {
      answers.remove(id);
    }
    final empty = !draftHasContent(answers);
    draft = draft.copy(
      version: config?.id ?? draft.version,
      seenIntro: true,
      updatedAt: empty ? null : DateTime.now(),
      clearUpdated: empty,
      answers: answers,
      clearSubmitted: true,
    );
    notifyListeners();
    _scheduleDraftWrite();
  }

  Draft _withoutBlankAnswers(Draft source) {
    final answers = Map<String, dynamic>.from(source.answers)
      ..removeWhere((_, value) => !answerHasContent(value));
    if (answers.length == source.answers.length) return source;
    final empty = answers.isEmpty;
    return source.copy(
      answers: answers,
      clearUpdated: empty,
      clearSubmitted: empty,
    );
  }

  Future<void> markIntroSeen() async {
    if (draft.seenIntro) return;
    draft = draft.copy(seenIntro: true, updatedAt: draft.updatedAt);
    notifyListeners();
    await flush();
  }

  Future<void> flush() {
    _draftTimer?.cancel();
    _draftTimer = null;
    return _store.writeDraft(draft);
  }

  void _scheduleDraftWrite() {
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 250), () {
      _store.writeDraft(draft);
    });
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    super.dispose();
  }
}
