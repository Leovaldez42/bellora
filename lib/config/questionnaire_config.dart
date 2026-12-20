const questionTypes = <String>{
  'textFields',
  'date',
  'singleSelect',
  'multiSelect',
  'place',
  'singleSelectWithToggle',
  'height',
  'slider',
  'pairedSelects',
  'selectAndChips',
  'fieldAndTitle',
  'shortText',
  'rangeSlider',
  'twoBuckets',
  'multiSelectAndText',
};

class PlaceGroup {
  const PlaceGroup({required this.state, required this.cities});

  final String state;
  final List<String> cities;
}

class QuestionSection {
  const QuestionSection({
    required this.id,
    required this.title,
    required this.questions,
    this.milestone,
  });

  final String id;
  final String title;
  final String? milestone;
  final List<Question> questions;
}

class Question {
  const Question({
    required this.id,
    required this.prompt,
    required this.type,
    required this.required,
    required this.usage,
    required this.weight,
    required this.privacy,
    required this.whyWeAsk,
    required this.helper,
    required this.canHide,
    required this.spec,
    required this.sectionId,
    required this.sectionTitle,
    required this.sectionNumber,
    required this.sectionCount,
  });

  final String id;
  final String prompt;
  final String type;
  final bool required;
  final List<String> usage;
  final int? weight;
  final String privacy;
  final String? whyWeAsk;
  final String? helper;
  final bool canHide;
  final Map<String, dynamic> spec;
  final String sectionId;
  final String sectionTitle;
  final int sectionNumber;
  final int sectionCount;
}

class QuestionnaireConfig {
  const QuestionnaireConfig({
    required this.id,
    required this.locale,
    required this.estimatedMinutes,
    required this.places,
    required this.sections,
    required this.questions,
  });

  final String id;
  final String locale;
  final int estimatedMinutes;
  final List<PlaceGroup> places;
  final List<QuestionSection> sections;
  final List<Question> questions;

  factory QuestionnaireConfig.parse(Object? json) {
    final root = _asMap(json, 'questionnaire');
    final id = _string(root['id'], 'id');
    final locale = _string(root['locale'], 'locale');
    final minutes = root['estimatedMinutes'];
    if (minutes is! num) {
      throw const FormatException('estimatedMinutes must be a number.');
    }
    final placeList = root['places'];
    final places = <PlaceGroup>[];
    if (placeList is List) {
      for (final item in placeList) {
        final map = _asMap(item, 'place');
        final cities = <String>[];
        final rawCities = map['cities'];
        if (rawCities is List) {
          for (final city in rawCities) {
            cities.add(city.toString());
          }
        }
        places.add(
          PlaceGroup(state: _string(map['state'], 'state'), cities: cities),
        );
      }
    }

    final rawSections = root['sections'];
    if (rawSections is! List || rawSections.isEmpty) {
      throw const FormatException('Questionnaire needs sections.');
    }
    final sectionCount = rawSections.length;
    final sections = <QuestionSection>[];
    final questions = <Question>[];
    final seen = <String>{};
    for (var index = 0; index < rawSections.length; index++) {
      final sectionMap = _asMap(rawSections[index], 'section');
      final sectionId = _string(sectionMap['id'], 'section.id');
      final title = _string(sectionMap['title'], 'section.title');
      final rawQuestions = sectionMap['questions'];
      if (rawQuestions is! List || rawQuestions.isEmpty) {
        throw FormatException('Section $sectionId has no questions.');
      }
      final sectionQuestions = <Question>[];
      for (final item in rawQuestions) {
        final map = _asMap(item, 'question');
        final qid = _string(map['id'], 'question.id');
        if (!seen.add(qid)) {
          throw FormatException('Duplicate question id $qid.');
        }
        final type = _string(map['type'], '$qid.type');
        if (!questionTypes.contains(type)) {
          throw FormatException('Unknown question type $type on $qid.');
        }
        final spec = map['spec'] == null
            ? <String, dynamic>{}
            : _asMap(map['spec'], '$qid.spec');
        final usage = <String>[];
        final rawUsage = map['usage'];
        if (rawUsage is List) {
          for (final tag in rawUsage) {
            usage.add(tag.toString());
          }
        }
        final weight = map['weight'];
        final question = Question(
          id: qid,
          prompt: _string(map['prompt'], '$qid.prompt'),
          type: type,
          required: map['required'] == true,
          usage: usage,
          weight: weight is num ? weight.toInt() : null,
          privacy: _string(map['privacy'], '$qid.privacy'),
          whyWeAsk: _optionalString(map['whyWeAsk']),
          helper: _optionalString(map['helper']),
          canHide: map['canHide'] == true,
          spec: spec,
          sectionId: sectionId,
          sectionTitle: title,
          sectionNumber: index + 1,
          sectionCount: sectionCount,
        );
        sectionQuestions.add(question);
        questions.add(question);
      }
      sections.add(
        QuestionSection(
          id: sectionId,
          title: title,
          milestone: _optionalString(sectionMap['milestone']),
          questions: sectionQuestions,
        ),
      );
    }
    return QuestionnaireConfig(
      id: id,
      locale: locale,
      estimatedMinutes: minutes.toInt(),
      places: places,
      sections: sections,
      questions: questions,
    );
  }
}

Map<String, dynamic> _asMap(Object? value, String label) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, entry) => MapEntry(key.toString(), entry));
  }
  throw FormatException('$label must be an object.');
}

String _string(Object? value, String label) {
  if (value is String && value.trim().isNotEmpty) return value;
  throw FormatException('$label must be text.');
}

String? _optionalString(Object? value) {
  if (value is String && value.trim().isNotEmpty) return value;
  return null;
}
