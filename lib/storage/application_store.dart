import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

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

  Future<void> delete(String uid) {
    return FirebaseFirestore.instance
        .collection('applications')
        .doc(uid)
        .delete();
  }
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
