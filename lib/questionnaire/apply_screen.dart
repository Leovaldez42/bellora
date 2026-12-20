import 'dart:io';

import 'package:bellora/auth/google_account.dart';
import 'package:bellora/config/questionnaire_config.dart';
import 'package:bellora/format/in_date.dart';
import 'package:bellora/questionnaire/answers.dart';
import 'package:bellora/questionnaire/question_fields.dart';
import 'package:bellora/routing/redirect.dart';
import 'package:bellora/state/app_controller.dart';
import 'package:bellora/storage/photo_store.dart';
import 'package:bellora/theme/bellora_colors.dart';
import 'package:bellora/theme/bellora_spacing.dart';
import 'package:bellora/widgets/bellora_widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

enum _ApplyStep { intro, resume, question, sectionDone, photo, review }

class ApplyScreen extends StatefulWidget {
  const ApplyScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  _ApplyStep _step = _ApplyStep.intro;
  int _index = 0;
  String? _error;
  bool _whyOpen = false;
  bool _submitting = false;

  QuestionnaireConfig get _config => widget.controller.config!;

  @override
  void initState() {
    super.initState();
    final answers = widget.controller.draft.answers;
    final next = firstUnansweredIndex(_config, answers);
    if (answers.isEmpty) {
      _step = _ApplyStep.intro;
    } else if (next == null && widget.controller.draft.photoPath == null) {
      _step = _ApplyStep.photo;
    } else if (next == null) {
      _step = _ApplyStep.review;
    } else {
      _index = next;
      _step = _ApplyStep.resume;
    }
  }

  Question get _question => _config.questions[_index];

  bool get _skipLabel {
    final question = _question;
    if (question.required) return false;
    return isBlankAnswer(
      question,
      widget.controller.draft.answers[question.id],
    );
  }

  Future<void> _leave() async {
    await widget.controller.markIntroSeen();
    await widget.controller.flush();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Saved'),
          content: const Text("You can finish later; we'll keep your place."),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Back to home'),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    context.go(homePath);
  }

  void _start() {
    final next = firstUnansweredIndex(_config, widget.controller.draft.answers);
    setState(() {
      _error = null;
      _whyOpen = false;
      if (next == null) {
        _step = widget.controller.draft.photoPath == null
            ? _ApplyStep.photo
            : _ApplyStep.review;
      } else {
        _index = next;
        _step = _ApplyStep.question;
      }
    });
    widget.controller.markIntroSeen();
  }

  void _back() {
    if (_step == _ApplyStep.review) {
      setState(() {
        _step = _ApplyStep.photo;
        _error = null;
      });
      return;
    }
    if (_step == _ApplyStep.photo) {
      setState(() {
        _index = _config.questions.length - 1;
        _step = _ApplyStep.question;
        _error = null;
      });
      return;
    }
    if (_step == _ApplyStep.sectionDone) {
      setState(() {
        _index = (_index - 1).clamp(0, _config.questions.length - 1);
        _step = _ApplyStep.question;
        _error = null;
      });
      return;
    }
    if (_step == _ApplyStep.question && _index > 0) {
      setState(() {
        _index -= 1;
        _error = null;
        _whyOpen = false;
      });
      return;
    }
    if (_step == _ApplyStep.question) {
      setState(() => _step = _ApplyStep.intro);
      return;
    }
    widget.controller.markIntroSeen();
    context.go(homePath);
  }

  Future<void> _next() async {
    final question = _question;
    var raw = widget.controller.draft.answers[question.id];
    if (question.type == 'rangeSlider' && !isAnswered(question, raw)) {
      raw = seedAgeRange(
        question,
        widget.controller.draft.answers,
        DateTime.now(),
      );
      widget.controller.saveAnswer(question.id, raw);
    }
    if (!question.required && isBlankAnswer(question, raw)) {
      widget.controller.saveAnswer(question.id, {'skipped': true});
      _advance();
      return;
    }
    final reason = invalidReason(question, raw);
    if (reason != null) {
      setState(() => _error = reason);
      return;
    }
    if (question.id == 'q2' && isUnder18Answer(raw, DateTime.now())) {
      await widget.controller.clearForUnderage();
      if (!mounted) return;
      context.go(underagePath);
      return;
    }
    _advance();
  }

  void _advance() {
    final next = _index + 1;
    if (next >= _config.questions.length) {
      setState(() {
        _step = _ApplyStep.photo;
        _error = null;
      });
      return;
    }
    final leaving = _config.questions[_index].sectionId;
    final entering = _config.questions[next].sectionId;
    setState(() {
      _index = next;
      _error = null;
      _whyOpen = false;
      _step = leaving == entering
          ? _ApplyStep.question
          : _ApplyStep.sectionDone;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _back();
          },
          child: BelloraPage(onBack: _back, footer: _footer(), child: _body()),
        );
      },
    );
  }

  Widget _body() {
    return switch (_step) {
      _ApplyStep.intro => _intro(),
      _ApplyStep.resume => _resume(),
      _ApplyStep.question => _questionBody(),
      _ApplyStep.sectionDone => _sectionDone(),
      _ApplyStep.photo => _photo(),
      _ApplyStep.review => _review(),
    };
  }

  Widget? _footer() {
    return switch (_step) {
      _ApplyStep.intro => BelloraPrimaryButton(
        label: 'Start',
        onPressed: _start,
      ),
      _ApplyStep.resume => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BelloraPrimaryButton(label: 'Continue', onPressed: _start),
          TextButton(
            onPressed: _leave,
            child: const Text('Save and finish later'),
          ),
        ],
      ),
      _ApplyStep.question => _questionFooter(),
      _ApplyStep.sectionDone => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BelloraPrimaryButton(
            label: 'Continue',
            onPressed: () => setState(() => _step = _ApplyStep.question),
          ),
          TextButton(
            onPressed: _leave,
            child: const Text('Save and finish later'),
          ),
        ],
      ),
      _ApplyStep.photo => _photoFooter(),
      _ApplyStep.review => _reviewFooter(),
    };
  }

  Widget _questionFooter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: BelloraSpacing.sm),
              child: Text(
                _error!,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: BelloraColors.of(context).error),
              ),
            ),
          ),
        Row(
          children: [
            TextButton(onPressed: _back, child: const Text('Back')),
            const SizedBox(width: BelloraSpacing.sm),
            Expanded(
              child: BelloraPrimaryButton(
                label: _skipLabel ? 'Skip for now' : 'Next',
                onPressed: _next,
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: _leave,
          child: const Text('Save and finish later'),
        ),
      ],
    );
  }

  Widget _intro() {
    final text = Theme.of(context).textTheme;
    final colors = BelloraColors.of(context);
    return ListView(
      children: [
        const SizedBox(height: BelloraSpacing.lg),
        Text('The application', style: text.headlineLarge),
        const SizedBox(height: BelloraSpacing.md),
        Text(
          'About ${_config.estimatedMinutes} minutes. Mostly taps. You can pause any time.',
          style: text.bodyLarge,
        ),
        const SizedBox(height: BelloraSpacing.sm),
        Text(
          '${_config.questions.length} questions in ${_config.sections.length} sections. After the questions, one photo for the team. Submit at the end to send your answers.',
          style: text.bodyLarge?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: BelloraSpacing.xl),
        const _LegendRow(icon: Icons.edit_outlined, label: 'Optional'),
        const _LegendRow(
          icon: Icons.visibility_off_outlined,
          label: 'You can hide this from your profile',
        ),
        const _LegendRow(
          icon: Icons.visibility_outlined,
          label: 'Shown on your profile',
        ),
        const _LegendRow(
          icon: Icons.lock_outline,
          label: 'Only our team sees this',
        ),
        const _LegendRow(
          icon: Icons.tune,
          label: 'Used for matching, not shown on your profile',
        ),
        const SizedBox(height: BelloraSpacing.md),
        Text(
          'Questions marked Required need an answer. You can skip the ones marked Optional.',
          style: text.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }

  Widget _resume() {
    final question = _question;
    final text = Theme.of(context).textTheme;
    final saved = widget.controller.draft.updatedAt;
    return ListView(
      children: [
        const SizedBox(height: BelloraSpacing.lg),
        Text('Welcome back.', style: text.headlineLarge),
        const SizedBox(height: BelloraSpacing.md),
        Text(
          "You're on Section ${question.sectionNumber} of ${question.sectionCount}, ${question.sectionTitle}.",
          style: text.bodyLarge,
        ),
        const SizedBox(height: BelloraSpacing.sm),
        Text(
          'Next open question: ${question.prompt}',
          style: text.bodyMedium?.copyWith(
            color: BelloraColors.of(context).textSecondary,
          ),
        ),
        if (saved != null) ...[
          const SizedBox(height: BelloraSpacing.sm),
          Text(
            'Last saved ${formatInDate(saved.toLocal())}.',
            style: text.bodySmall?.copyWith(
              color: BelloraColors.of(context).textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _questionBody() {
    final question = _question;
    final text = Theme.of(context).textTheme;
    final colors = BelloraColors.of(context);
    final inSection = _config.questions
        .where((item) => item.sectionId == question.sectionId)
        .toList();
    final position = inSection.indexWhere((item) => item.id == question.id);
    final progress = inSection.isEmpty
        ? 0.0
        : (position + 1) / inSection.length;
    final saved = widget.controller.draft.updatedAt;
    return ListView(
      children: [
        const SizedBox(height: BelloraSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: SmallCapsLabel(
                label:
                    'Section ${question.sectionNumber} of ${question.sectionCount}',
              ),
            ),
            const SizedBox(width: BelloraSpacing.xs),
            RequirementTag(required: question.required),
          ],
        ),
        const SizedBox(height: BelloraSpacing.xs),
        Semantics(
          label:
              'Section ${question.sectionNumber} of ${question.sectionCount}, ${question.sectionTitle}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 2,
              backgroundColor: colors.hairline,
              color: colors.gold,
            ),
          ),
        ),
        const SizedBox(height: BelloraSpacing.xs),
        Text(
          question.sectionTitle,
          style: text.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: BelloraSpacing.lg),
        PrivacyLine(label: question.privacy, icons: privacyIcons(question)),
        const SizedBox(height: BelloraSpacing.md),
        Text(question.prompt, style: text.headlineMedium),
        if (question.helper != null) ...[
          const SizedBox(height: BelloraSpacing.sm),
          Text(
            question.helper!,
            style: text.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
        ],
        if (question.whyWeAsk != null) ...[
          TextButton(
            onPressed: () => setState(() => _whyOpen = !_whyOpen),
            child: Text(_whyOpen ? 'Hide why we ask' : 'Why we ask'),
          ),
          if (_whyOpen) Text(question.whyWeAsk!, style: text.bodyMedium),
        ],
        const SizedBox(height: BelloraSpacing.md),
        QuestionFields(
          key: ValueKey(question.id),
          question: question,
          places: _config.places,
          allAnswers: widget.controller.draft.answers,
          onChanged: (answer) {
            setState(() => _error = null);
            widget.controller.saveAnswer(question.id, answer);
          },
        ),
        if (!question.required) ...[
          const SizedBox(height: BelloraSpacing.sm),
          Text(
            'You can skip this one.',
            style: text.bodySmall?.copyWith(color: colors.textSecondary),
          ),
        ],
        if (saved != null) ...[
          const SizedBox(height: BelloraSpacing.sm),
          Text(
            'Saved on this phone.',
            style: text.bodySmall?.copyWith(color: colors.textSecondary),
          ),
        ],
        const SizedBox(height: BelloraSpacing.lg),
      ],
    );
  }

  Widget _sectionDone() {
    final finished = _config.questions[_index - 1];
    final upcoming = _question;
    final text = Theme.of(context).textTheme;
    return ListView(
      children: [
        const SizedBox(height: BelloraSpacing.xxl),
        Text('Section done. Saved.', style: text.headlineLarge),
        const SizedBox(height: BelloraSpacing.md),
        Text('Next: ${upcoming.sectionTitle}.', style: text.bodyLarge),
        const SizedBox(height: BelloraSpacing.sm),
        Text(
          'You finished ${finished.sectionTitle}.',
          style: text.bodyMedium?.copyWith(
            color: BelloraColors.of(context).textSecondary,
          ),
        ),
      ],
    );
  }

  int get _missing {
    final answers = widget.controller.draft.answers;
    return _config.questions.where((question) {
      return question.required && !isAnswered(question, answers[question.id]);
    }).length;
  }

  bool get _hasPhoto {
    final path = widget.controller.draft.photoPath;
    return path != null && File(path).existsSync();
  }

  Future<void> _takePhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 70,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length > applicationPhotoMaxBytes) {
        if (mounted) {
          setState(() => _error = 'Take another photo.');
        }
        return;
      }
      await widget.controller.savePhoto(picked.path);
      if (mounted) setState(() => _error = null);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not open the camera. Try again.');
      }
    }
  }

  Widget _photoFooter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: BelloraSpacing.sm),
            child: Text(
              _error!,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: BelloraColors.of(context).error),
            ),
          ),
        BelloraPrimaryButton(
          label: 'Next',
          onPressed: _hasPhoto
              ? () => setState(() {
                  _step = _ApplyStep.review;
                  _error = null;
                })
              : null,
        ),
        TextButton(
          onPressed: _leave,
          child: const Text('Save and finish later'),
        ),
      ],
    );
  }

  Widget _photo() {
    final text = Theme.of(context).textTheme;
    final colors = BelloraColors.of(context);
    final path = widget.controller.draft.photoPath;
    return ListView(
      children: [
        const SizedBox(height: BelloraSpacing.lg),
        const PrivacyLine(
          label: 'Only our team sees this. It is not shown to other members while Bellora is waitlisting.',
          icons: [Icons.lock_outline],
        ),
        const SizedBox(height: BelloraSpacing.md),
        Text('A photo for the team', style: text.headlineLarge),
        const SizedBox(height: BelloraSpacing.sm),
        Text(
          'Take one photo with the front camera so we can filter fakes. This is not a liveness check.',
          style: text.bodyLarge?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: BelloraSpacing.lg),
        if (_hasPhoto && path != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(BelloraSpacing.radiusCard),
            child: Image.file(
              File(path),
              height: 280,
              width: double.infinity,
              fit: BoxFit.cover,
              semanticLabel: 'The photo for the team',
            ),
          ),
          const SizedBox(height: BelloraSpacing.md),
        ],
        BelloraSecondaryButton(
          label: _hasPhoto ? 'Take it again' : 'Take a photo',
          onPressed: _takePhoto,
        ),
      ],
    );
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      if (widget.controller.session?.uid == null) {
        final account = await signInWithGoogle();
        if (account == null) {
          if (mounted) {
            setState(() => _error = 'Google sign-in was closed. Try again.');
          }
          return;
        }
        await widget.controller.attachGoogle(
          uid: account.uid,
          email: account.email,
        );
      }
      await widget.controller.submitApplication();
    } catch (error) {
      if (mounted) {
        setState(
          () => _error =
              googleSignInFailureOrNull(error) ??
              (error is StateError
                  ? error.message
                  : 'Could not send the application. Check the connection and try again.'),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _reviewFooter() {
    if (_missing > 0 || !_hasPhoto) {
      return BelloraPrimaryButton(label: 'Back to home', onPressed: _leave);
    }
    final signedIn = widget.controller.session?.uid != null;
    final sent = widget.controller.draft.submittedAt != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: BelloraSpacing.sm),
            child: Text(
              _error!,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: BelloraColors.of(context).error),
            ),
          ),
        BelloraPrimaryButton(
          label: _submitting
              ? 'Sending…'
              : sent
              ? 'Send again'
              : signedIn
              ? 'Submit application'
              : 'Submit with Google',
          onPressed: _submitting ? null : _submit,
        ),
        TextButton(onPressed: _leave, child: const Text('Back to home')),
      ],
    );
  }

  Widget _review() {
    final text = Theme.of(context).textTheme;
    final colors = BelloraColors.of(context);
    final answers = widget.controller.draft.answers;
    final missing = _missing;
    final sent = widget.controller.draft.submittedAt != null;
    final signedIn = widget.controller.session?.uid != null;
    final String message;
    if (missing > 0) {
      message = '$missing required answers are still open.';
    } else if (!_hasPhoto) {
      message = 'One photo for the team is still needed.';
    } else if (!signedIn) {
      message = 'Every required answer is on this phone. Sign in with Google to send the application.';
    } else if (sent) {
      message = 'Sent. Bellora has your application.';
    } else {
      message =
          'Every required answer is ready. Submit to send the application.';
    }
    return ListView(
      children: [
        const SizedBox(height: BelloraSpacing.lg),
        Text('Your answers', style: text.headlineLarge),
        const SizedBox(height: BelloraSpacing.sm),
        Text(
          message,
          style: text.bodyLarge?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: BelloraSpacing.lg),
        for (final section in _config.sections) ...[
          Text(section.title, style: text.titleLarge),
          const SizedBox(height: BelloraSpacing.xs),
          for (final question in section.questions)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(question.prompt, style: text.bodyLarge),
              subtitle: Text(
                answerSummary(question, answers[question.id]),
                style: text.bodyMedium?.copyWith(
                  color:
                      question.required &&
                          !isAnswered(question, answers[question.id])
                      ? colors.error
                      : colors.textSecondary,
                ),
              ),
              onTap: () {
                final index = _config.questions.indexWhere(
                  (item) => item.id == question.id,
                );
                if (index < 0) return;
                setState(() {
                  _index = index;
                  _step = _ApplyStep.question;
                  _error = null;
                });
              },
            ),
          const SizedBox(height: BelloraSpacing.md),
        ],
        Text('Photo', style: text.titleLarge),
        const SizedBox(height: BelloraSpacing.xs),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('A photo for the team', style: text.bodyLarge),
          subtitle: Text(
            _hasPhoto ? 'Added. Only the team sees this.' : 'Still needed.',
            style: text.bodyMedium?.copyWith(
              color: _hasPhoto ? colors.textSecondary : colors.error,
            ),
          ),
          onTap: () {
            setState(() {
              _step = _ApplyStep.photo;
              _error = null;
            });
          },
        ),
      ],
    );
  }
}

List<IconData> privacyIcons(Question question) {
  final text = question.privacy.toLowerCase();
  final withoutNegatives = text
      .replaceAll('not shown', '')
      .replaceAll('never shown', '');
  final optional = !question.required || text.contains('optional');
  final canHide = question.canHide || text.contains('you can hide');
  final teamOnly =
      text.contains('only for our team') ||
      text.contains('only our review team') ||
      text.contains('only our team');
  final shown = withoutNegatives.contains('shown');
  final notShown = text.contains('not shown') || text.contains('never shown');
  final matching =
      question.usage.contains('matching') || text.contains('matching');
  final icons = <IconData>[];
  if (optional) icons.add(Icons.edit_outlined);
  if (canHide) icons.add(Icons.visibility_off_outlined);
  if (shown) icons.add(Icons.visibility_outlined);
  if (teamOnly) icons.add(Icons.lock_outline);
  if (matching && notShown && !shown) icons.add(Icons.tune);
  if (icons.isEmpty) icons.add(Icons.lock_outline);
  return icons;
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: BelloraSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 20, color: BelloraColors.of(context).goldText),
          const SizedBox(width: BelloraSpacing.sm),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}
