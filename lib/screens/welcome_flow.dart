import 'package:bellora/routing/redirect.dart';
import 'package:bellora/state/app_controller.dart';
import 'package:bellora/theme/bellora_colors.dart';
import 'package:bellora/theme/bellora_spacing.dart';
import 'package:bellora/widgets/bellora_widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final error = controller.loadError;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(BelloraSpacing.screen),
            child: error == null
                ? const BelloraWordmark()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const BelloraWordmark(),
                      const SizedBox(height: BelloraSpacing.lg),
                      Text(
                        'The questionnaire could not be read on this phone.',
                        style: Theme.of(context).textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _panels = [
    (
      'No swiping.',
      'Bellora is a quiet place to apply. There is no feed, no likes, and nothing to swipe.',
    ),
    (
      'A real team reads every application.',
      'A person reviews each application. Cities are kept near an even balance of women and men.',
    ),
    (
      'One hand-picked match, plus a short list.',
      'After you are accepted, you get one introduction chosen by the team, and a short list. You decide who to talk to.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BelloraColors.of(context);
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: BelloraSpacing.maxWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BelloraWordmark(),
                  const SizedBox(height: BelloraSpacing.md),
                  Text(
                    'Meet someone worth meeting.',
                    style: text.bodyLarge?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final pageHeight = (constraints.maxHeight - 160).clamp(
                          96.0,
                          220.0,
                        );
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: pageHeight,
                              child: PageView(
                                controller: _controller,
                                onPageChanged: (page) =>
                                    setState(() => _page = page),
                                children: [
                                  for (final panel in _panels)
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          panel.$1,
                                          style: text.headlineLarge,
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(
                                          height: BelloraSpacing.sm,
                                        ),
                                        Text(
                                          panel.$2,
                                          style: text.bodyLarge,
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: BelloraSpacing.md),
                            Semantics(
                              label: 'Panel ${_page + 1} of ${_panels.length}',
                              child: Row(
                                children: [
                                  for (var i = 0; i < _panels.length; i++)
                                    Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          right: i == _panels.length - 1
                                              ? 0
                                              : 6,
                                        ),
                                        child: Container(
                                          height: 2,
                                          color: i <= _page
                                              ? colors.gold
                                              : colors.hairline,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: BelloraSpacing.lg),
                            BelloraPrimaryButton(
                              label: 'Get started',
                              onPressed: () => context.go(signUpPath),
                            ),
                            const SizedBox(height: BelloraSpacing.sm),
                            BelloraSecondaryButton(
                              label: 'I already have an account',
                              onPressed: () =>
                                  context.go('$signUpPath?mode=sign-in'),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: () => context.push(whyPath),
                      child: const Text('Why Bellora asks personal questions'),
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: () => context.push(founderPath),
                      child: const Text('A note from the founder'),
                    ),
                  ),
                  Text(
                    'No ads. No selling data. Ever.',
                    style: text.bodyMedium,
                    textAlign: TextAlign.center,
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

class FounderNoteScreen extends StatelessWidget {
  const FounderNoteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BelloraColors.of(context);
    return BelloraPage(
      onBack: () => context.pop(),
      child: ListView(
        children: [
          const SizedBox(height: BelloraSpacing.md),
          Text('A note from the founder', style: text.headlineLarge),
          const SizedBox(height: BelloraSpacing.lg),
          ExcludeSemantics(
            child: Container(
              width: 88,
              height: 88,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: colors.hairline),
                color: colors.surface,
              ),
              child: Text(
                'B',
                style: text.displayLarge?.copyWith(fontWeight: FontWeight.w400),
              ),
            ),
          ),
          const SizedBox(height: BelloraSpacing.xs),
          Text(
            'Portrait to come',
            style: text.bodySmall?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: BelloraSpacing.lg),
          Text(
            'A short note will sit here, in the founder’s own words, beside a real photograph. It is not written yet.',
            style: text.bodyLarge,
          ),
          const SizedBox(height: BelloraSpacing.lg),
          Text('No ads. No selling data. Ever.', style: text.titleLarge),
          TextButton(
            onPressed: () => context.push('/legal/privacy'),
            child: const Text('Privacy notice'),
          ),
        ],
      ),
    );
  }
}

class WhyScreen extends StatelessWidget {
  const WhyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BelloraColors.of(context);
    const paragraphs = [
      'The form is how a person reads an application. There is no swipe.',
      'Each question says who can see the answer: your profile, matching, or only the team.',
      'Some answers are only for the team. Income is one of those. It is never shown, never used to match, and never a gate.',
      'There is no caste or community question.',
      'You can pause and come back. A draft stays on this phone until you submit.',
    ];
    return BelloraPage(
      onBack: () => context.pop(),
      child: ListView(
        children: [
          const SizedBox(height: BelloraSpacing.md),
          Text(
            'Why Bellora asks personal questions',
            style: text.headlineLarge,
          ),
          const SizedBox(height: BelloraSpacing.lg),
          for (final paragraph in paragraphs) ...[
            Text(paragraph, style: text.bodyLarge),
            const SizedBox(height: BelloraSpacing.md),
          ],
          Text(
            'Sensitive questions also carry a short line on why they are asked.',
            style: text.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.docId});

  final String docId;

  @override
  Widget build(BuildContext context) {
    final doc = _docs[docId];
    final text = Theme.of(context).textTheme;
    return BelloraPage(
      onBack: () => context.pop(),
      child: ListView(
        children: [
          const SizedBox(height: BelloraSpacing.md),
          Text(doc?.title ?? 'Not found', style: text.headlineLarge),
          const SizedBox(height: BelloraSpacing.lg),
          if (doc == null)
            Text('This page is not in the preview.', style: text.bodyLarge)
          else
            for (final paragraph in doc.paragraphs) ...[
              Text(paragraph, style: text.bodyLarge),
              const SizedBox(height: BelloraSpacing.md),
            ],
          Text(
            'Version: not published. Date: not set.',
            style: text.bodySmall?.copyWith(
              color: BelloraColors.of(context).textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalDoc {
  const _LegalDoc(this.title, this.paragraphs);

  final String title;
  final List<String> paragraphs;
}

const _placeholder =
    'This notice is not published yet. The full text will be written with legal review before anyone can create a real account. These words are a placeholder. They are not in force.';

const _docs = {
  'terms': _LegalDoc('Terms of Use', [
    _placeholder,
    'The terms will cover membership, acceptable use, and how introductions work.',
  ]),
  'privacy': _LegalDoc('Privacy notice', [
    _placeholder,
    'The notice will cover what Bellora keeps, who can see it, and how to delete it. The promise already stands: no ads, and no selling data.',
  ]),
  'rules': _LegalDoc('Community rules', [
    _placeholder,
    'The rules will cover how people treat one another, and how reports are handled. A named contact for grievances will be published before beta.',
  ]),
};

class UnderageScreen extends StatelessWidget {
  const UnderageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return BelloraPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Text('Bellora is for adults', style: text.headlineLarge),
          const SizedBox(height: BelloraSpacing.md),
          Text(
            'Bellora is for people who are 18 or older. We have not kept what you entered.',
            style: text.bodyLarge,
          ),
          const Spacer(),
          BelloraPrimaryButton(
            label: 'Back to the start',
            onPressed: () => context.go(welcomePath),
          ),
          const SizedBox(height: BelloraSpacing.md),
        ],
      ),
    );
  }
}
