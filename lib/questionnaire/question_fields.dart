import 'package:bellora/config/questionnaire_config.dart';
import 'package:bellora/format/in_date.dart';
import 'package:bellora/questionnaire/answers.dart';
import 'package:bellora/theme/bellora_colors.dart';
import 'package:bellora/theme/bellora_spacing.dart';
import 'package:material_ui/material_ui.dart';

class QuestionFields extends StatefulWidget {
  const QuestionFields({
    super.key,
    required this.question,
    required this.places,
    required this.allAnswers,
    required this.onChanged,
  });

  final Question question;
  final List<PlaceGroup> places;
  final Map<String, dynamic> allAnswers;
  final ValueChanged<Map<String, dynamic>> onChanged;

  @override
  State<QuestionFields> createState() => _QuestionFieldsState();
}

class _QuestionFieldsState extends State<QuestionFields> {
  late Map<String, dynamic> _value;
  final Map<String, TextEditingController> _texts = {};
  late final TextEditingController _search = TextEditingController();
  String? _browsingState;

  @override
  void initState() {
    super.initState();
    final existing = asAnswerMap(widget.allAnswers[widget.question.id]);
    _value = existing == null
        ? <String, dynamic>{}
        : Map<String, dynamic>.from(existing);
    if (widget.question.type == 'rangeSlider' && _value['min'] == null) {
      _value = seedAgeRange(widget.question, widget.allAnswers, DateTime.now());
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _emit();
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _texts.values) {
      controller.dispose();
    }
    _search.dispose();
    super.dispose();
  }

  void _emit() {
    if (widget.question.canHide && _value['showOnProfile'] == null) {
      _value['showOnProfile'] = true;
    }
    setState(() {});
    widget.onChanged(Map<String, dynamic>.from(_value));
  }

  TextEditingController _text(String id, String initial) {
    return _texts.putIfAbsent(id, () {
      final controller = TextEditingController(text: initial);
      return controller;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _body(),
        if (widget.question.canHide) ...[
          const SizedBox(height: BelloraSpacing.md),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show on my profile'),
            subtitle: const Text('You can change this later.'),
            value: _value['showOnProfile'] != false,
            onChanged: (on) {
              _value['showOnProfile'] = on;
              _emit();
            },
          ),
        ],
      ],
    );
  }

  Widget _body() {
    switch (widget.question.type) {
      case 'textFields':
        return _textFields();
      case 'date':
        return _dateField();
      case 'singleSelect':
        return _singleSelect(widget.question.spec['options']);
      case 'singleSelectWithToggle':
        return _selectWithToggle();
      case 'multiSelect':
        return _multiSelect();
      case 'place':
        return _placeField();
      case 'height':
        return _heightField();
      case 'slider':
        return _sliderField();
      case 'pairedSelects':
        return _paired();
      case 'selectAndChips':
        return _selectAndChips();
      case 'fieldAndTitle':
        return _fieldAndTitle();
      case 'shortText':
        return _shortText();
      case 'rangeSlider':
        return _rangeField();
      case 'twoBuckets':
        return _buckets();
      case 'multiSelectAndText':
        return _multiAndText();
      default:
        return const Text('This question type is not in the preview.');
    }
  }

  Widget _textFields() {
    final fields = widget.question.spec['fields'];
    if (fields is! List) return const SizedBox.shrink();
    return Column(
      children: [
        for (final field in fields)
          if (field is Map) ...[
            _labeledField(
              id: field['id'].toString(),
              label: field['label'].toString(),
              hint: field['hint']?.toString(),
              maxLength: field['maxLength'] is num
                  ? (field['maxLength'] as num).toInt()
                  : 40,
            ),
            const SizedBox(height: BelloraSpacing.sm),
          ],
      ],
    );
  }

  Widget _labeledField({
    required String id,
    required String label,
    String? hint,
    int maxLength = 80,
    int maxLines = 1,
  }) {
    final controller = _text(id, (_value[id] as String?) ?? '');
    return TextField(
      controller: controller,
      maxLength: maxLength,
      maxLines: maxLines,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: label, hintText: hint),
      onChanged: (text) {
        _value[id] = text;
        _emit();
      },
    );
  }

  Widget _dateField() {
    final colors = BelloraColors.of(context);
    final raw = _value['date'];
    final date = raw is String ? parseIsoDate(raw) : null;
    return OutlinedButton(
      onPressed: () async {
        final today = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          locale: const Locale('en', 'IN'),
          initialDate:
              date ?? DateTime(today.year - 28, today.month, today.day),
          firstDate: DateTime(1920),
          lastDate: today,
          helpText: 'When is your birthday?',
        );
        if (picked == null) return;
        _value['date'] = isoDate(picked);
        _emit();
      },
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          date == null ? 'Choose a date' : formatInDate(date),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: date == null ? colors.textSecondary : colors.text,
          ),
        ),
      ),
    );
  }

  Widget _singleSelect(Object? rawOptions, {String valueKey = 'value'}) {
    final options = _optionMaps(rawOptions);
    final selected = _value[valueKey] as String?;
    final chosen = options.cast<Map?>().where((option) {
      return option?['id'] == selected;
    });
    final textLabel = chosen.isEmpty ? null : chosen.first?['textLabel'];
    final textMax = chosen.isEmpty ? 40 : chosen.first?['textMax'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final option in options)
          _choiceTile(
            label: option['label'].toString(),
            selected: selected == option['id'],
            checkbox: false,
            onTap: () {
              _value[valueKey] = option['id'];
              if (option['textLabel'] == null) _value.remove('text');
              _emit();
            },
          ),
        if (textLabel is String) ...[
          const SizedBox(height: BelloraSpacing.xs),
          _labeledField(
            id: 'text',
            label: textLabel,
            maxLength: textMax is num ? textMax.toInt() : 40,
          ),
        ],
      ],
    );
  }

  Widget _selectWithToggle() {
    final toggle = widget.question.spec['toggle'];
    final toggleId = toggle is Map ? toggle['id'].toString() : 'abroad';
    final toggleLabel = toggle is Map
        ? toggle['label'].toString()
        : 'Also open to settling abroad';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _singleSelect(widget.question.spec['options']),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(toggleLabel),
          value: _value[toggleId] == true,
          onChanged: (on) {
            _value[toggleId] = on;
            _emit();
          },
        ),
      ],
    );
  }

  Widget _multiSelect() {
    final options = _optionMaps(widget.question.spec['options']);
    final values = stringList(_value['values']);
    final exact = _int(widget.question.spec['exact']);
    final max = _int(widget.question.spec['max']);
    final chips = widget.question.spec['presentation'] == 'chips';
    final counter = exact != null
        ? '${values.length} of $exact selected'
        : max != null
        ? '${values.length} selected, up to $max'
        : '${values.length} selected';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          counter,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: BelloraColors.of(context).textSecondary),
        ),
        const SizedBox(height: BelloraSpacing.sm),
        if (chips)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in options)
                FilterChip(
                  label: Text(option['label'].toString()),
                  selected: values.contains(option['id']),
                  onSelected: (_) => _toggleMulti(
                    option['id'].toString(),
                    exact: exact,
                    max: max,
                  ),
                ),
            ],
          )
        else
          for (final option in options)
            _choiceTile(
              label: option['label'].toString(),
              selected: values.contains(option['id']),
              checkbox: true,
              onTap: () =>
                  _toggleMulti(option['id'].toString(), exact: exact, max: max),
            ),
      ],
    );
  }

  void _toggleMulti(String id, {int? exact, int? max}) {
    final values = stringList(_value['values']);
    if (values.contains(id)) {
      values.remove(id);
    } else {
      final cap = exact ?? max;
      if (cap != null && values.length >= cap) return;
      values.add(id);
    }
    _value['values'] = values;
    _emit();
  }

  Widget _placeField() {
    final city = (_value['city'] as String?)?.trim() ?? '';
    final state = (_value['state'] as String?)?.trim() ?? '';
    if (_value.containsKey('somewhereElse')) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _labeledField(
            id: 'somewhereElse',
            label: 'Where are you based?',
            maxLength: 80,
          ),
          TextButton(
            onPressed: () {
              _value.remove('somewhereElse');
              _emit();
            },
            child: const Text('Choose a listed city instead'),
          ),
        ],
      );
    }
    if (city.isNotEmpty && state.isNotEmpty) {
      return _selectedPlace('$city, $state');
    }
    final query = _search.text.trim().toLowerCase();
    final results = <_PlaceHit>[];
    if (query.isNotEmpty) {
      for (final place in widget.places) {
        final stateMatch = place.state.toLowerCase().contains(query);
        for (final name in place.cities) {
          if (stateMatch || name.toLowerCase().contains(query)) {
            results.add(_PlaceHit(state: place.state, city: name));
          }
        }
      }
    } else if (_browsingState != null) {
      final group = widget.places.where((place) {
        return place.state == _browsingState;
      });
      if (group.isNotEmpty) {
        for (final name in group.first.cities) {
          results.add(_PlaceHit(state: group.first.state, city: name));
        }
      }
    }
    final shown = results.take(8).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _search,
          decoration: const InputDecoration(labelText: 'Search state or city'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: BelloraSpacing.sm),
        if (_browsingState != null && query.isEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _browsingState = null),
              child: const Text('All states'),
            ),
          ),
        for (final hit in shown)
          _choiceTile(
            label: '${hit.city}, ${hit.state}',
            selected: false,
            checkbox: false,
            onTap: () {
              _value
                ..remove('somewhereElse')
                ..['state'] = hit.state
                ..['city'] = hit.city;
              _emit();
            },
          ),
        if (query.isEmpty && _browsingState == null)
          for (final place in widget.places)
            _choiceTile(
              label: place.state,
              selected: false,
              checkbox: false,
              onTap: () => setState(() => _browsingState = place.state),
            ),
        _choiceTile(
          label: 'Somewhere else',
          selected: false,
          checkbox: false,
          onTap: () {
            _value
              ..remove('state')
              ..remove('city')
              ..['somewhereElse'] = '';
            _emit();
          },
        ),
      ],
    );
  }

  Widget _selectedPlace(String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleLarge),
        TextButton(
          onPressed: () {
            _value
              ..remove('state')
              ..remove('city')
              ..remove('somewhereElse');
            _search.clear();
            _browsingState = null;
            _emit();
          },
          child: const Text('Change'),
        ),
      ],
    );
  }

  Widget _heightField() {
    final min = _int(widget.question.spec['minCm']) ?? 120;
    final max = _int(widget.question.spec['maxCm']) ?? 220;
    final unit = _value['unit'] == 'ft' ? 'ft' : 'cm';
    final selected = _value['cm'] is num;
    final cm = selected
        ? (_value['cm'] as num).toInt().clamp(min, max)
        : ((min + max) / 2).round();
    final colors = BelloraColors.of(context);
    final shown = unit == 'ft' ? _feet(cm) : '$cm cm';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          selected ? shown : 'Slide to a height, or leave this blank.',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Slider(
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: max - min,
          value: cm.toDouble(),
          label: shown,
          onChanged: (value) {
            _value['cm'] = value.round();
            _value['unit'] = unit;
            _emit();
          },
        ),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              onPressed: () {
                _value['unit'] = 'cm';
                _emit();
              },
              child: Text(
                unit == 'cm' ? 'Centimetres · selected' : 'Centimetres',
              ),
            ),
            TextButton(
              onPressed: () {
                _value['unit'] = 'ft';
                _emit();
              },
              child: Text(unit == 'ft' ? 'Feet · selected' : 'Feet'),
            ),
          ],
        ),
        Text(
          'This one is optional. Next skips it if you leave the slider alone.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }

  Widget _sliderField() {
    final min = (_int(widget.question.spec['min']) ?? 1).toDouble();
    final max = (_int(widget.question.spec['max']) ?? 5).toDouble();
    final set = _value['value'] is num;
    final current = set ? (_value['value'] as num).toDouble() : (min + max) / 2;
    final colors = BelloraColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          set
              ? '${current.round()} of ${max.round()}'
              : 'Move the slider to answer.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        Slider(
          value: current.clamp(min, max),
          min: min,
          max: max,
          divisions: (max - min).round(),
          onChanged: (value) {
            _value['value'] = value.round();
            _emit();
          },
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                widget.question.spec['minLabel']?.toString() ?? '',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.textSecondary),
              ),
            ),
            Expanded(
              child: Text(
                widget.question.spec['maxLabel']?.toString() ?? '',
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _rangeField() {
    final min = (_int(widget.question.spec['min']) ?? 18).toDouble();
    final max = (_int(widget.question.spec['max']) ?? 70).toDouble();
    var start = (_value['min'] as num?)?.toDouble() ?? 26;
    var end = (_value['max'] as num?)?.toDouble() ?? 34;
    start = start.clamp(min, max);
    end = end.clamp(min, max);
    if (start >= end) {
      start = min;
      end = max;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'From ${start.round()} to ${end.round()}',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        RangeSlider(
          values: RangeValues(start, end),
          min: min,
          max: max,
          divisions: (max - min).round(),
          onChanged: (values) {
            _value['min'] = values.start.round();
            _value['max'] = values.end.round();
            _emit();
          },
        ),
      ],
    );
  }

  Widget _paired() {
    final parts = widget.question.spec['parts'];
    if (parts is! List) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final part in parts)
          if (part is Map) ...[
            Text(
              part['label'].toString(),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: BelloraSpacing.xs),
            _singleSelect(part['options'], valueKey: part['id'].toString()),
            const SizedBox(height: BelloraSpacing.md),
          ],
      ],
    );
  }

  Widget _selectAndChips() {
    final select = widget.question.spec['select'];
    final chips = widget.question.spec['chips'];
    if (select is! Map || chips is! Map) return const SizedBox.shrink();
    final chipId = chips['id'].toString();
    final values = stringList(_value[chipId]);
    final max = _int(chips['max']) ?? 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          select['label'].toString(),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: BelloraSpacing.xs),
        _singleSelect(select['options'], valueKey: select['id'].toString()),
        const SizedBox(height: BelloraSpacing.md),
        Text(
          '${chips['label']} · ${values.length} of $max',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: BelloraSpacing.xs),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in _optionMaps(chips['options']))
              FilterChip(
                label: Text(option['label'].toString()),
                selected: values.contains(option['id']),
                onSelected: (_) {
                  final id = option['id'].toString();
                  final next = stringList(_value[chipId]);
                  if (next.contains(id)) {
                    next.remove(id);
                  } else if (next.length < max) {
                    next.add(id);
                  }
                  _value[chipId] = next;
                  _emit();
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _fieldAndTitle() {
    final title = widget.question.spec['title'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _singleSelect(widget.question.spec['options']),
        if (title is Map) ...[
          const SizedBox(height: BelloraSpacing.sm),
          _labeledField(
            id: 'title',
            label: title['label'].toString(),
            maxLength: _int(title['maxLength']) ?? 60,
          ),
        ],
      ],
    );
  }

  Widget _shortText() {
    final max = _int(widget.question.spec['maxLength']) ?? 300;
    final min = _int(widget.question.spec['minLength']) ?? 0;
    final controller = _text('text', (_value['text'] as String?) ?? '');
    final colors = BelloraColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          maxLength: max,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(alignLabelWithHint: true),
          onChanged: (text) {
            _value['text'] = text;
            _emit();
          },
        ),
        if (min > 0)
          Text(
            'At least $min characters.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.textSecondary),
          ),
      ],
    );
  }

  Widget _buckets() {
    final options = _optionMaps(widget.question.spec['options']);
    final must = stringList(_value['must']);
    final nice = stringList(_value['nice']);
    final mustMax = _int(widget.question.spec['mustMax']);
    final niceMax = _int(widget.question.spec['niceMax']) ?? 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Must-haves ${must.length}. Nice-to-haves ${nice.length} of $niceMax.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: BelloraColors.of(context).textSecondary),
        ),
        const SizedBox(height: BelloraSpacing.sm),
        for (final option in options)
          _bucketRow(
            id: option['id'].toString(),
            label: option['label'].toString(),
            must: must,
            nice: nice,
            mustMax: mustMax,
            niceMax: niceMax,
          ),
      ],
    );
  }

  Widget _bucketRow({
    required String id,
    required String label,
    required List<String> must,
    required List<String> nice,
    required int? mustMax,
    required int niceMax,
  }) {
    final inMust = must.contains(id);
    final inNice = nice.contains(id);
    return Padding(
      padding: const EdgeInsets.only(bottom: BelloraSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
          _bucketChoice(
            label: 'Must',
            selected: inMust,
            enabled: mustMax == null || inMust || must.length < mustMax,
            onTap: () => _setBucket(
              id,
              'must',
              mustMax: mustMax,
              niceMax: niceMax,
            ),
          ),
          const SizedBox(width: BelloraSpacing.xs),
          _bucketChoice(
            label: 'Nice',
            selected: inNice,
            enabled: inNice || nice.length < niceMax,
            onTap: () => _setBucket(
              id,
              'nice',
              mustMax: mustMax,
              niceMax: niceMax,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bucketChoice({
    required String label,
    required bool selected,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    final colors = BelloraColors.of(context);
    final text = Theme.of(context).textTheme.bodyMedium;
    return SizedBox(
      width: 72,
      height: BelloraSpacing.minTarget,
      child: Material(
        color: selected ? colors.accentTint : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BelloraSpacing.radiusControl),
          side: BorderSide(
            color: selected ? colors.accentBorder : colors.hairline,
          ),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(BelloraSpacing.radiusControl),
          child: Center(
            child: Text(
              label,
              style: text?.copyWith(
                color: !enabled
                    ? colors.textSecondary
                    : selected
                    ? colors.accent
                    : colors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _setBucket(
    String id,
    String which, {
    required int? mustMax,
    required int niceMax,
  }) {
    final must = stringList(_value['must']);
    final nice = stringList(_value['nice']);
    if (which == 'must') {
      if (must.contains(id)) {
        must.remove(id);
      } else if (mustMax == null || must.length < mustMax) {
        nice.remove(id);
        must.add(id);
      }
    } else if (nice.contains(id)) {
      nice.remove(id);
    } else if (nice.length < niceMax) {
      must.remove(id);
      nice.add(id);
    }
    _value['must'] = must;
    _value['nice'] = nice;
    _emit();
  }

  Widget _multiAndText() {
    final note = widget.question.spec['note'];
    final max = note is Map ? _int(note['maxLength']) ?? 100 : 100;
    final label = note is Map ? note['label'].toString() : 'Anything else?';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _multiSelect(),
        const SizedBox(height: BelloraSpacing.md),
        _labeledField(id: 'note', label: label, maxLength: max, maxLines: 3),
      ],
    );
  }

  Widget _choiceTile({
    required String label,
    required bool selected,
    required bool checkbox,
    required VoidCallback onTap,
  }) {
    final colors = BelloraColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BelloraSpacing.xs),
      child: Material(
        color: selected ? colors.accentTint : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BelloraSpacing.radiusControl),
          side: BorderSide(
            color: selected ? colors.accentBorder : colors.hairline,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(BelloraSpacing.radiusControl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: BelloraSpacing.minTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: BelloraSpacing.md,
                vertical: 14,
              ),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? (checkbox
                              ? Icons.check_box_outlined
                              : Icons.radio_button_checked)
                        : (checkbox
                              ? Icons.check_box_outline_blank
                              : Icons.radio_button_unchecked),
                    color: selected ? colors.accent : colors.controlOutline,
                    size: 22,
                  ),
                  const SizedBox(width: BelloraSpacing.sm),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceHit {
  const _PlaceHit({required this.state, required this.city});

  final String state;
  final String city;
}

List<Map<dynamic, dynamic>> _optionMaps(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map) item,
  ];
}

int? _int(Object? value) => value is num ? value.toInt() : null;

String _feet(int cm) {
  final inches = (cm / 2.54).round();
  final feet = inches ~/ 12;
  final inch = inches % 12;
  return '$feet ft $inch in';
}
