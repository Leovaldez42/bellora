import 'dart:typed_data';

import 'package:bellora/storage/application_store.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a submitted application keeps answers, time, and photo bytes', () {
    final submitted = submittedApplicationFrom({
      'questionnaireVersion': 'v1',
      'submittedAt': DateTime.utc(2026, 12, 20, 19, 38, 17),
      'answers': {
        'q1': {'firstName': 'Leo'},
      },
      'photo': Uint8List.fromList([0xff, 0xd8, 0xff]),
    });

    expect(submitted, isNotNull);
    expect(submitted!.version, 'v1');
    expect(submitted.submittedAt, DateTime.utc(2026, 12, 20, 19, 38, 17));
    expect(submitted.answers['q1'], {'firstName': 'Leo'});
    expect(submitted.photo, Uint8List.fromList([0xff, 0xd8, 0xff]));
  });

  test('a missing or empty application is not restored', () {
    expect(submittedApplicationFrom(null), isNull);
    expect(submittedApplicationFrom({'answers': <String, dynamic>{}}), isNull);
  });

  test('Firestore timestamps and blobs become local values', () {
    final submitted = submittedApplicationFrom({
      'questionnaireVersion': 'v1',
      'submittedAt': Timestamp.fromDate(DateTime.utc(2026, 12, 20, 19, 38, 17)),
      'answers': {
        'q3': {'value': 'woman'},
      },
      'photo': Blob(Uint8List.fromList([1, 2, 3])),
    });

    expect(submitted, isNotNull);
    expect(
      submitted!.submittedAt?.millisecondsSinceEpoch,
      DateTime.utc(2026, 12, 20, 19, 38, 17).millisecondsSinceEpoch,
    );
    expect(submitted.photo, Uint8List.fromList([1, 2, 3]));
  });
}
