import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class SubmittedApplication {
  const SubmittedApplication({
    required this.version,
    required this.submittedAt,
    required this.answers,
    required this.photo,
  });

  final String version;
  final DateTime? submittedAt;
  final Map<String, dynamic> answers;
  final Uint8List? photo;
}

class ApplicationStore {
  Future<void> save({
    required String uid,
    required String? email,
    required String version,
    required Map<String, dynamic> answers,
    required Uint8List photo,
  }) {
    return FirebaseFirestore.instance.collection('applications').doc(uid).set({
      'email': email,
      'questionnaireVersion': version,
      'submittedAt': FieldValue.serverTimestamp(),
      'answers': _plain(answers),
      'photo': Blob(photo),
    }, SetOptions(merge: true));
  }

  Future<SubmittedApplication?> read(String uid) async {
    if (Firebase.apps.isEmpty) return null;
    final snap = await FirebaseFirestore.instance
        .collection('applications')
        .doc(uid)
        .get();
    if (!snap.exists) return null;
    return submittedApplicationFrom(snap.data());
  }

  Future<void> delete(String uid) {
    return FirebaseFirestore.instance
        .collection('applications')
        .doc(uid)
        .delete();
  }
}

SubmittedApplication? submittedApplicationFrom(Map<String, dynamic>? data) {
  if (data == null) return null;
  final rawAnswers = _plain(data['answers']);
  if (rawAnswers is! Map || rawAnswers.isEmpty) return null;
  final answers = rawAnswers.map(
    (key, value) => MapEntry(key.toString(), value),
  );
  final version = data['questionnaireVersion'];
  return SubmittedApplication(
    version: version is String && version.isNotEmpty ? version : 'v1',
    submittedAt: _submittedAt(data['submittedAt']),
    answers: answers,
    photo: _photoBytes(data['photo']),
  );
}

DateTime? _submittedAt(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}

Uint8List? _photoBytes(Object? value) {
  if (value is Blob) return value.bytes;
  if (value is Uint8List) return value;
  if (value is List<int>) return Uint8List.fromList(value);
  return null;
}

Object? _plain(Object? value) {
  if (value is Map) {
    return value.map((key, item) => MapEntry(key.toString(), _plain(item)));
  }
  if (value is List) {
    return value.map(_plain).toList();
  }
  if (value is String || value is num || value is bool || value == null) {
    return value;
  }
  return value.toString();
}
