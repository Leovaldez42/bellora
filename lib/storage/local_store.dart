import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalSession {
  const LocalSession({
    required this.method,
    required this.email,
    required this.consentedAt,
    required this.answersConsent,
    required this.selfieConsent,
    required this.notificationConsent,
    required this.marketingConsent,
    this.uid,
  });

  final String method;
  final String? email;
  final String? uid;
  final DateTime consentedAt;
  final bool answersConsent;
  final bool selfieConsent;
  final bool notificationConsent;
  final bool marketingConsent;

  Map<String, dynamic> toJson() {
    return {
      'method': method,
      'email': email,
      'uid': uid,
      'consentedAt': consentedAt.toIso8601String(),
      'answersConsent': answersConsent,
      'selfieConsent': selfieConsent,
      'notificationConsent': notificationConsent,
      'marketingConsent': marketingConsent,
    };
  }

  static LocalSession? fromJson(Object? json) {
    if (json is! Map) return null;
    final method = json['method'];
    final consented = json['consentedAt'];
    if (method is! String || consented is! String) return null;
    final at = DateTime.tryParse(consented);
    if (at == null) return null;
    final email = json['email'];
    final uid = json['uid'];
    return LocalSession(
      method: method,
      email: email is String && email.isNotEmpty ? email : null,
      uid: uid is String && uid.isNotEmpty ? uid : null,
      consentedAt: at,
      answersConsent: json['answersConsent'] == true,
      selfieConsent: json['selfieConsent'] == true,
      notificationConsent: json['notificationConsent'] == true,
      marketingConsent: json['marketingConsent'] == true,
    );
  }
}

class Draft {
  const Draft({
    required this.version,
    required this.seenIntro,
    required this.updatedAt,
    required this.answers,
    this.submittedAt,
    this.photoPath,
  });

  final String version;
  final bool seenIntro;
  final DateTime? updatedAt;
  final DateTime? submittedAt;
  final Map<String, dynamic> answers;
  final String? photoPath;

  static const empty = Draft(
    version: 'v1',
    seenIntro: false,
    updatedAt: null,
    answers: <String, dynamic>{},
  );

  Draft copy({
    String? version,
    bool? seenIntro,
    DateTime? updatedAt,
    Map<String, dynamic>? answers,
    DateTime? submittedAt,
    String? photoPath,
    bool clearUpdated = false,
    bool clearSubmitted = false,
    bool clearPhoto = false,
  }) {
    return Draft(
      version: version ?? this.version,
      seenIntro: seenIntro ?? this.seenIntro,
      updatedAt: clearUpdated ? null : (updatedAt ?? this.updatedAt),
      answers: answers ?? this.answers,
      submittedAt: clearSubmitted ? null : (submittedAt ?? this.submittedAt),
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'seenIntro': seenIntro,
      'updatedAt': updatedAt?.toIso8601String(),
      'submittedAt': submittedAt?.toIso8601String(),
      'answers': answers,
      'photoPath': photoPath,
    };
  }

  static Draft fromJson(Object? json) {
    if (json is! Map) return empty;
    final answers = json['answers'];
    final updated = json['updatedAt'];
    final submitted = json['submittedAt'];
    final photoPath = json['photoPath'];
    return Draft(
      version: json['version'] is String ? json['version'] as String : 'v1',
      seenIntro: json['seenIntro'] == true,
      updatedAt: updated is String ? DateTime.tryParse(updated) : null,
      submittedAt: submitted is String ? DateTime.tryParse(submitted) : null,
      answers: answers is Map
          ? answers.map((key, value) => MapEntry(key.toString(), value))
          : <String, dynamic>{},
      photoPath: photoPath is String && photoPath.isNotEmpty ? photoPath : null,
    );
  }
}

class LocalStore {
  static const _themeKey = 'bellora.theme';
  static const _sessionKey = 'bellora.session';
  static const _draftKey = 'bellora.draft';

  Future<ThemeMode> readTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return switch (prefs.getString(_themeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> writeTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_themeKey, value);
  }

  Future<LocalSession?> readSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return LocalSession.fromJson(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  Future<void> writeSession(LocalSession? session) async {
    final prefs = await SharedPreferences.getInstance();
    if (session == null) {
      await prefs.remove(_sessionKey);
      return;
    }
    await prefs.setString(_sessionKey, jsonEncode(session.toJson()));
  }

  Future<Draft> readDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);
    if (raw == null || raw.isEmpty) return Draft.empty;
    try {
      return Draft.fromJson(jsonDecode(raw));
    } on FormatException {
      return Draft.empty;
    }
  }

  Future<void> writeDraft(Draft draft) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftKey, jsonEncode(draft.toJson()));
  }
}
