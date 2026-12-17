import 'package:bellora/config/questionnaire_config.dart';
import 'package:bellora/format/in_date.dart';

List<String> stringList(Object? raw) {
  if (raw is! List) return <String>[];
  return [for (final item in raw) item.toString()];
}

Map<String, dynamic>? asAnswerMap(Object? raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) {
    return raw.map((key, value) => MapEntry(key.toString(), value));
  }
  return null;
}

bool looksLikeContact(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return false;
  final compact = trimmed.replaceAll(RegExp(r'[\s\-()]'), '');
  if (RegExp(r'(?:\+91)?[6-9]\d{9}').hasMatch(compact)) return true;
  if (RegExp(r'\d{10,}').hasMatch(compact)) return true;
  if (RegExp(
    r'(https?:\/\/|www\.|wa\.me|t\.me|instagram\.com|linkedin\.com)',
    caseSensitive: false,
  ).hasMatch(trimmed)) {
    return true;
  }
  if (RegExp(r'(^|\s)@[A-Za-z0-9_.]{3,}').hasMatch(trimmed)) return true;
  if (RegExp(r'[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}')
      .hasMatch(trimmed)) {
    return true;
  }
  return false;
}

bool isAnswered(Question question, Object? raw) {
  final map = asAnswerMap(raw);
  if (map == null) return false;
  if (map['skipped'] == true) return !question.required;
  switch (question.type) {
    case 'textFields':
      return _requiredFieldsFilled(question, map);
    case 'date':
      final date = map['date'];
      return date is String && parseIsoDate(date) != null;
    case 'singleSelect':
    case 'singleSelectWithToggle':
      return _selectionAnswered(question, map);
    case 'multiSelect':
      return _multiAnswered(question, stringList(map['values']));
    case 'place':
      final elsewhere = (map['somewhereElse'] as String?)?.trim() ?? '';
      if (elsewhere.isNotEmpty) return true;
      final state = (map['state'] as String?)?.trim() ?? '';
      final city = (map['city'] as String?)?.trim() ?? '';
      return state.isNotEmpty && city.isNotEmpty;
    case 'height':
      return map['cm'] is num;
    case 'slider':
      return map['value'] is num;
    case 'pairedSelects':
      final parts = question.spec['parts'];
      if (parts is! List) return false;
      for (final part in parts) {
        if (part is! Map) return false;
        final value = map[part['id']];
        if (value is! String || value.isEmpty) return false;
      }
      return parts.isNotEmpty;
    case 'selectAndChips':
      final select = question.spec['select'];
      if (select is! Map) return false;
      final selected = map[select['id']];
      if (selected is! String || selected.isEmpty) return false;
      final chips = question.spec['chips'];
      if (chips is! Map) return true;
      final values = stringList(map[chips['id']]);
      final min = chips['min'] is num ? (chips['min'] as num).toInt() : 0;
      final max = chips['max'] is num ? (chips['max'] as num).toInt() : 99;
      return values.length >= min && values.length <= max;
    case 'fieldAndTitle':
      final value = map['value'];
      if (value is! String || value.isEmpty) return false;
      final title = (map['title'] as String?) ?? '';
      final titleSpec = question.spec['title'];
      final max = titleSpec is Map && titleSpec['maxLength'] is num
          ? (titleSpec['maxLength'] as num).toInt()
          : 60;
      return title.trim().length <= max;
    case 'shortText':
      final text = (map['text'] as String?)?.trim() ?? '';
      if (text.isEmpty) return false;
      final min = _specInt(question, 'minLength') ?? 0;
      final max = _specInt(question, 'maxLength') ?? 300;
      if (text.length < min || text.length > max) return false;
      if (question.spec['checkContact'] == true && looksLikeContact(text)) {
        return false;
      }
      return true;
    case 'rangeSlider':
      final min = map['min'];
      final max = map['max'];
      return min is num && max is num && min < max;
    case 'twoBuckets':
      final must = stringList(map['must']);
      final nice = stringList(map['nice']);
      final mustMax = _specInt(question, 'mustMax');
      final niceMax = _specInt(question, 'niceMax');
      if ((mustMax != null && must.length > mustMax) ||
          (niceMax != null && nice.length > niceMax)) {
        return false;
      }
      if (must.toSet().intersection(nice.toSet()).isNotEmpty) return false;
      return must.isNotEmpty || nice.isNotEmpty;
    case 'multiSelectAndText':
      final values = stringList(map['values']);
      final note = (map['note'] as String?)?.trim() ?? '';
      final noteSpec = question.spec['note'];
      final max = noteSpec is Map && noteSpec['maxLength'] is num
          ? (noteSpec['maxLength'] as num).toInt()
          : 100;
      if (note.length > max) return false;
      if (noteSpec is Map &&
          noteSpec['checkContact'] == true &&
          note.isNotEmpty &&
          looksLikeContact(note)) {
        return false;
      }
      return values.isNotEmpty || note.isNotEmpty;
    default:
      return false;
  }
}

bool isBlankAnswer(Question question, Object? raw) {
  final map = asAnswerMap(raw);
  if (map == null || map['skipped'] == true) return true;
  switch (question.type) {
    case 'shortText':
      return ((map['text'] as String?) ?? '').trim().isEmpty;
    case 'height':
      return map['cm'] == null;
    case 'slider':
      return map['value'] == null;
    case 'singleSelect':
    case 'singleSelectWithToggle':
      final value = map['value'];
      return value is! String || value.isEmpty;
    case 'multiSelect':
      return stringList(map['values']).isEmpty;
    case 'multiSelectAndText':
      return stringList(map['values']).isEmpty &&
          ((map['note'] as String?) ?? '').trim().isEmpty;
    case 'place':
      final elsewhere = ((map['somewhereElse'] as String?) ?? '').trim();
      final city = ((map['city'] as String?) ?? '').trim();
      return elsewhere.isEmpty && city.isEmpty;
    case 'textFields':
      final fields = question.spec['fields'];
      if (fields is! List) return true;
      for (final field in fields) {
        if (field is! Map) continue;
        final text = ((map[field['id']] as String?) ?? '').trim();
        if (text.isNotEmpty) return false;
      }
      return true;
    case 'fieldAndTitle':
      final value = map['value'];
      return value is! String || value.isEmpty;
    case 'pairedSelects':
    case 'selectAndChips':
    case 'rangeSlider':
    case 'twoBuckets':
    case 'date':
      return !isAnswered(question, map);
    default:
      return !isAnswered(question, map);
  }
}

String? invalidReason(Question question, Object? raw) {
  if (isAnswered(question, raw)) return null;
  final map = asAnswerMap(raw);
  switch (question.type) {
    case 'textFields':
      final fields = question.spec['fields'];
      if (fields is List) {
        for (final field in fields) {
          if (field is! Map || field['required'] == false) continue;
          final text = ((map?[field['id']] as String?) ?? '').trim();
          if (text.isEmpty) {
            return 'Please add your ${field['label']}.';
          }
        }
      }
      return 'Please fill in the required fields.';
    case 'date':
      return 'Please choose your birthday.';
    case 'shortText':
      final text = ((map?['text'] as String?) ?? '').trim();
      final min = _specInt(question, 'minLength') ?? 0;
      if (text.isEmpty) return 'Please write an answer.';
      if (text.length < min) {
        return 'Please write at least $min characters.';
      }
      if (question.spec['checkContact'] == true && looksLikeContact(text)) {
        return "Keep contact details out for now. It's safer.";
      }
      return 'Please shorten this answer.';
    case 'multiSelect':
      final exact = _specInt(question, 'exact');
      if (exact != null) return 'Please choose $exact.';
      return 'Please choose at least one.';
    case 'place':
      return 'Please choose a city, or tell us where you are.';
    case 'slider':
      return 'Please move the slider to answer.';
    case 'pairedSelects':
      return 'Please answer both parts.';
    case 'selectAndChips':
      return 'Please choose a work rhythm.';
    case 'fieldAndTitle':
      return 'Please choose a field.';
    case 'twoBuckets':
      return 'Please choose at least one must-have or nice-to-have.';
    case 'multiSelectAndText':
      final note = ((map?['note'] as String?) ?? '').trim();
      if (note.isNotEmpty && looksLikeContact(note)) {
        return "Keep contact details out for now. It's safer.";
      }
      return 'Please choose an answer, or skip this one.';
    case 'singleSelect':
    case 'singleSelectWithToggle':
      final value = map?['value'];
      if (value is String && value.isNotEmpty) {
        return 'Please add a few words.';
      }
      return 'Please choose an answer.';
    case 'height':
      return 'Choose a height, or leave this one blank.';
    case 'rangeSlider':
      return 'Please set an age range.';
    default:
      return 'Please answer this one.';
  }
}

bool answerHasContent(Object? raw) {
  final map = asAnswerMap(raw);
  if (map == null || map.isEmpty) return false;
  if (map['skipped'] == true) return true;
  for (final entry in map.entries) {
    if (entry.key == 'showOnProfile') continue;
    final value = entry.value;
    if (value is String && value.trim().isNotEmpty) return true;
    if (value is num || value is bool) return true;
    if (value is List && value.isNotEmpty) return true;
    if (value is Map && value.isNotEmpty) return true;
  }
  return false;
}

bool draftHasContent(Map<String, dynamic> answers) {
  for (final value in answers.values) {
    if (answerHasContent(value)) return true;
  }
  return false;
}

bool isUnder18Answer(Object? raw, DateTime today) {
  final map = asAnswerMap(raw);
  final date = map?['date'];
  if (date is! String) return false;
  final birthday = parseIsoDate(date);
  if (birthday == null) return false;
  return ageOn(birthday, today) < 18;
}

int? firstUnansweredIndex(
  QuestionnaireConfig config,
  Map<String, dynamic> answers,
) {
  for (var index = 0; index < config.questions.length; index++) {
    final question = config.questions[index];
    if (!isAnswered(question, answers[question.id])) return index;
  }
  return null;
}

Map<String, dynamic> seedAgeRange(
  Question question,
  Map<String, dynamic> answers,
  DateTime today,
) {
  final minBound = _specInt(question, 'min') ?? 18;
  final maxBound = _specInt(question, 'max') ?? 70;
  var start = 26;
  var end = 34;
  final dob = asAnswerMap(answers['q2']);
  final rawDate = dob?['date'];
  if (rawDate is String) {
    final date = parseIsoDate(rawDate);
    if (date != null) {
      final age = _clampInt(ageOn(date, today), minBound, maxBound);
      start = _clampInt(age - 3, minBound, maxBound);
      end = _clampInt(age + 5, minBound, maxBound);
      if (start >= end) {
        start = minBound;
        end = maxBound;
      }
    }
  }
  start = _clampInt(start, minBound, maxBound);
  end = _clampInt(end, minBound, maxBound);
  if (start >= end) {
    start = minBound;
    end = maxBound;
  }
  return {'min': start, 'max': end};
}

String answerSummary(Question question, Object? raw) {
  final map = asAnswerMap(raw);
  if (map != null && map['skipped'] == true) return 'Skipped';
  if (!isAnswered(question, raw) || map == null) {
    return question.required ? 'Still needed' : 'Not answered';
  }
  switch (question.type) {
    case 'textFields':
      final first = (map['firstName'] as String?)?.trim() ?? '';
      return first.isEmpty ? 'Saved' : first;
    case 'date':
      final date = parseIsoDate(map['date'].toString());
      return date == null ? 'Saved' : formatInDate(date);
    case 'singleSelect':
    case 'singleSelectWithToggle':
      final label = _optionLabel(question.spec['options'], map['value']);
      final text = (map['text'] as String?)?.trim() ?? '';
      if (text.isNotEmpty) return '$label ($text)';
      if (map['abroad'] == true) return '$label, open to settling abroad';
      return label;
    case 'multiSelect':
      return _labels(question.spec['options'], stringList(map['values']));
    case 'place':
      final elsewhere = (map['somewhereElse'] as String?)?.trim() ?? '';
      if (elsewhere.isNotEmpty) return elsewhere;
      return '${map['city']}, ${map['state']}';
    case 'height':
      final cm = map['cm'];
      return cm is num ? '${cm.toInt()} cm' : 'Saved';
    case 'slider':
      final value = map['value'];
      return value is num ? '${value.toInt()} of 5' : 'Saved';
    case 'pairedSelects':
      final parts = question.spec['parts'];
      if (parts is! List) return 'Saved';
      final bits = <String>[];
      for (final part in parts) {
        if (part is! Map) continue;
        bits.add(
          '${part['label']}: ${_optionLabel(part['options'], map[part['id']])}',
        );
      }
      return bits.join('. ');
    case 'selectAndChips':
      final select = question.spec['select'];
      final chips = question.spec['chips'];
      final rhythm = select is Map
          ? _optionLabel(select['options'], map[select['id']])
          : 'Saved';
      final weekend = chips is Map
          ? _labels(chips['options'], stringList(map[chips['id']]))
          : '';
      if (weekend.isEmpty || weekend == 'Not answered') return rhythm;
      return '$rhythm. Weekends: $weekend';
    case 'fieldAndTitle':
      final field = _optionLabel(question.spec['options'], map['value']);
      final title = (map['title'] as String?)?.trim() ?? '';
      if (title.isEmpty) return field;
      return '$field, $title';
    case 'shortText':
      final text = (map['text'] as String?)?.trim() ?? '';
      if (text.length <= 72) return text;
      return '${text.substring(0, 72)}…';
    case 'rangeSlider':
      return '${map['min']}–${map['max']}';
    case 'twoBuckets':
      final must = _labels(question.spec['options'], stringList(map['must']));
      final nice = _labels(question.spec['options'], stringList(map['nice']));
      return 'Must: $must. Nice: $nice';
    case 'multiSelectAndText':
      final chosen = _labels(
        question.spec['options'],
        stringList(map['values']),
      );
      final note = (map['note'] as String?)?.trim() ?? '';
      if (note.isEmpty) return chosen;
      if (chosen == 'Not answered') return note;
      return '$chosen. $note';
    default:
      return 'Saved';
  }
}

String? profileFirstName(Map<String, dynamic> answers) {
  final map = asAnswerMap(answers['q1']);
  final name = (map?['firstName'] as String?)?.trim() ?? '';
  if (name.isEmpty) return null;
  return name;
}

bool _requiredFieldsFilled(Question question, Map<String, dynamic> map) {
  final fields = question.spec['fields'];
  if (fields is! List || fields.isEmpty) return false;
  for (final field in fields) {
    if (field is! Map || field['required'] == false) continue;
    final text = ((map[field['id']] as String?) ?? '').trim();
    if (text.isEmpty) return false;
  }
  return true;
}

bool _selectionAnswered(Question question, Map<String, dynamic> map) {
  final value = map['value'];
  if (value is! String || value.isEmpty) return false;
  final option = _findOption(question.spec['options'], value);
  if (option != null && option['textLabel'] != null) {
    return ((map['text'] as String?) ?? '').trim().isNotEmpty;
  }
  return true;
}

bool _multiAnswered(Question question, List<String> values) {
  final exact = _specInt(question, 'exact');
  final min = _specInt(question, 'min') ?? 1;
  final max = _specInt(question, 'max');
  if (exact != null) return values.length == exact;
  if (values.length < min) return false;
  if (max != null && values.length > max) return false;
  return true;
}

int? _specInt(Question question, String key) {
  final value = question.spec[key];
  if (value is num) return value.toInt();
  return null;
}

int _clampInt(int value, int min, int max) {
  if (value < min) return min;
  if (value > max) return max;
  return value;
}

Map<dynamic, dynamic>? _findOption(Object? options, Object? id) {
  if (options is! List || id == null) return null;
  for (final option in options) {
    if (option is Map && option['id'] == id) return option;
  }
  return null;
}

String _optionLabel(Object? options, Object? id) {
  final option = _findOption(options, id);
  final label = option?['label'];
  if (label is String && label.isNotEmpty) return label;
  return 'Saved';
}

String _labels(Object? options, List<String> ids) {
  if (ids.isEmpty) return 'Not answered';
  return ids.map((id) => _optionLabel(options, id)).join(', ');
}
