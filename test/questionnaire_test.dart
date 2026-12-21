import 'dart:convert';
import 'dart:io';

import 'package:bellora/config/questionnaire_config.dart';
import 'package:bellora/format/in_date.dart';
import 'package:bellora/questionnaire/answers.dart';
import 'package:bellora/storage/local_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late QuestionnaireConfig config;

  setUpAll(() {
    final file = File('assets/questionnaire/v1.json');
    config = QuestionnaireConfig.parse(jsonDecode(file.readAsStringSync()));
  });

  test('config is 9 sections and 35 questions', () {
    expect(config.id, 'v1');
    expect(config.sections, hasLength(9));
    expect(config.questions, hasLength(35));
    expect(config.questions.map((question) => question.id).toList(), [
      'q1',
      'q2',
      'q3',
      'q4',
      'q5',
      'q6',
      'q7',
      'q8',
      'q9',
      'q10',
      'q11',
      'q14',
      'q16',
      'q17',
      'q18',
      'q20',
      'q21',
      'q23',
      'q22',
      'q24',
      'q25',
      'q26',
      'q27',
      'q28',
      'q29',
      'q30',
      'q31',
      'q32',
      'q33',
      'q34',
      'q35',
      'q36',
      'q37',
      'q38',
      'q39',
    ]);
    expect(
      config.questions.where((question) => !question.required).map((q) => q.id),
      ['q8', 'q20', 'q23', 'q29', 'q33', 'q34', 'q35', 'q39'],
    );
    expect(
      config.questions.where((question) => question.canHide).map((q) => q.id),
      ['q14', 'q22'],
    );
    final firmNos = config.questions.firstWhere(
      (question) => question.id == 'q39',
    );
    final options = firmNos.spec['options'];
    expect(options, isA<List>());
    final ids = [
      for (final option in options as List)
        if (option is Map) option['id'],
    ];
    expect(ids, isNot(contains('married')));
    expect(ids, isNot(contains('children')));
    expect(ids, contains('smoking'));
  });

  test('resume lands on the first unanswered question', () {
    expect(firstUnansweredIndex(config, {}), 0);
    final answers = <String, dynamic>{
      'q1': {'firstName': 'Ananya', 'surname': 'Iyer'},
    };
    expect(firstUnansweredIndex(config, answers), 1);
    answers['q2'] = {'skipped': true};
    expect(isAnswered(config.questions[1], answers['q2']), isFalse);
    expect(firstUnansweredIndex(config, answers), 1);
  });

  test('every chapter has a milestone and every question has whyWeAsk', () {
    expect(config.sections, hasLength(9));
    for (final section in config.sections) {
      expect(section.milestone, isNotNull);
      expect(section.milestone, isNotEmpty);
    }
    for (final question in config.questions) {
      expect(question.whyWeAsk, isNotNull);
      expect(question.whyWeAsk, isNotEmpty);
    }
    expect(
      config.questions.firstWhere((q) => q.id == 'q22').whyWeAsk,
      'It helps us find someone whose habits suit yours. You can hide this from your profile.',
    );
  });

  test('q33 can be skipped', () {
    final prompt = config.questions.firstWhere((q) => q.id == 'q33');
    expect(prompt.required, isFalse);
    expect(isAnswered(prompt, {'skipped': true}), isTrue);
    expect(isBlankAnswer(prompt, {'text': '   '}), isTrue);
    expect(isAnswered(prompt, {'text': 'Too short'}), isFalse);
  });

  test('old drafts with removed answers still resume', () {
    final answers = <String, dynamic>{
      'q1': {'firstName': 'Ananya', 'surname': 'Iyer'},
      'q12': {'value': 'no'},
      'q13': {'value': 'open'},
      'q15': {'value': 3},
      'q19': {'value': 2},
    };
    expect(firstUnansweredIndex(config, answers), 1);
    expect(
      config.questions.map((question) => question.id),
      isNot(contains('q12')),
    );
  });

  test('optional skip counts and contact details do not', () {
    final sunday = config.questions.firstWhere(
      (question) => question.id == 'q34',
    );
    expect(isAnswered(sunday, {'skipped': true}), isTrue);
    expect(isBlankAnswer(sunday, null), isTrue);
    expect(
      isAnswered(sunday, {'text': 'A quiet morning, then a long walk.'}),
      isTrue,
    );
    expect(isAnswered(sunday, {'text': 'Ping me on 9876543210'}), isFalse);
    expect(
      invalidReason(sunday, {'text': 'Ping me on 9876543210'}),
      contains('safer'),
    );
  });

  test('age is a calendar age', () {
    expect(ageOn(DateTime(2008, 12, 16), DateTime(2026, 12, 16)), 18);
    expect(ageOn(DateTime(2008, 12, 17), DateTime(2026, 12, 16)), 17);
    expect(
      isUnder18Answer({'date': '2008-12-17'}, DateTime(2026, 12, 16)),
      isTrue,
    );
    expect(
      isUnder18Answer({'date': '2008-12-16'}, DateTime(2026, 12, 16)),
      isFalse,
    );
  });

  test('age range starts near the birthday on file', () {
    final range = config.questions.firstWhere(
      (question) => question.id == 'q36',
    );
    final seeded = seedAgeRange(range, {
      'q2': {'date': '1996-06-01'},
    }, DateTime(2026, 12, 16));
    expect(seeded['min'], 27);
    expect(seeded['max'], 35);
  });

  test('draft keeps the photo path', () {
    const draft = Draft(
      version: 'v1',
      seenIntro: true,
      updatedAt: null,
      answers: <String, dynamic>{},
      photoPath: '/tmp/bellora-application-photo.jpg',
    );
    final restored = Draft.fromJson(draft.toJson());
    expect(restored.photoPath, '/tmp/bellora-application-photo.jpg');
    expect(restored.copy(clearPhoto: true).photoPath, isNull);
  });
}
