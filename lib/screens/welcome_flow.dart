import 'package:bellora/routing/redirect.dart';
import 'package:bellora/state/app_controller.dart';
import 'package:bellora/theme/bellora_colors.dart';
import 'package:bellora/theme/bellora_spacing.dart';
import 'package:bellora/widgets/bellora_widgets.dart';
import 'package:bellora/widgets/meeting_rings.dart';
import 'package:bellora/widgets/reveal.dart';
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
      'One introduction, chosen with care.',
      'No feed, no likes, nothing to swipe. A person reads your application and chooses who you meet.',
    ),
    (
      'A real team reads every application.',
      'Each application is read by a person, not a score.',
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
    final pageHeight = 220 * MediaQuery.textScalerOf(context).scale(1);
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: BelloraSpacing.maxWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                BelloraSpacing.screen,
                24,
                BelloraSpacing.screen,
                12,
              ),
              children: [
                const Reveal(child: BelloraWordmark()),
                const SizedBox(height: BelloraSpacing.sm),
                Reveal(
                  delay: const Duration(milliseconds: 120),
                  child: Text(
                    'Meet someone worth meeting.',
                    style: text.bodyLarge?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: BelloraSpacing.md),
                const Reveal(
                  delay: Duration(milliseconds: 60),
                  duration: Duration(milliseconds: 900),
                  offset: 0,
                  child: MeetingRings(height: 140, arrive: true),
                ),
                const SizedBox(height: BelloraSpacing.md),
                Reveal(
                  delay: const Duration(milliseconds: 320),
                  child: SizedBox(
                    height: pageHeight,
                    child: PageView(
                      controller: _controller,
                      onPageChanged: (page) => setState(() => _page = page),
                      children: [
                        for (final panel in _panels)
                          SingleChildScrollView(
                            child: Column(
                              children: [
                                Text(
                                  panel.$1,
                                  style: text.headlineLarge,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: BelloraSpacing.sm),
                                Text(
                                  panel.$2,
                                  style: text.bodyLarge,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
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
                              right: i == _panels.length - 1 ? 0 : 6,
                            ),
                            child: Container(
                              height: 2,
                              color: i <= _page ? colors.gold : colors.hairline,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: BelloraSpacing.lg),
                Reveal(
                  delay: const Duration(milliseconds: 480),
                  child: PressScale(
                    child: BelloraPrimaryButton(
                      label: 'Get started',
                      onPressed: () => context.go(signUpPath),
                    ),
                  ),
                ),
                Reveal(
                  delay: const Duration(milliseconds: 600),
                  child: Column(
                    children: [
                      Text(
                        'About 9 minutes to apply. Pause any time.',
                        style: text.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Center(
                        child: TextButton(
                          onPressed: () => context.push(whyPath),
                          child: const Text(
                            'Why Bellora asks personal questions',
                          ),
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
              ],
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
    return BelloraPage(
      onBack: () => context.pop(),
      child: ListView(
        children: [
          const SizedBox(height: BelloraSpacing.md),
          Text('A note from the founder', style: text.headlineLarge),
          const SizedBox(height: BelloraSpacing.lg),
          ClipRRect(
            borderRadius: BorderRadius.circular(BelloraSpacing.radiusCard),
            child: Image.asset(
              'assets/founder/gaurav.jpg',
              semanticLabel: 'Gaurav',
            ),
          ),
          const SizedBox(height: BelloraSpacing.sm),
          Text('Gaurav', style: text.bodyLarge),
          const SizedBox(height: BelloraSpacing.lg),
          Text(
            'I made Bellora because the other apps felt loud. A feed, a score, and a lot of people you were never going to meet.',
            style: text.bodyLarge,
          ),
          const SizedBox(height: BelloraSpacing.md),
          Text(
            'This one is a waitlist. You write an application. A person reads it. When introductions start, you get one match the team chose, and a short list. There is nothing to swipe.',
            style: text.bodyLarge,
          ),
          const SizedBox(height: BelloraSpacing.md),
          Text(
            'We do not run ads, and we do not sell what you write. Your surname, and your income if you choose to share it, stay with the team. There is no question about caste.',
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
            Text('This page is not in the app.', style: text.bodyLarge)
          else
            for (final block in doc.blocks) ...[
              if (block.heading != null) ...[
                Text(block.heading!, style: text.titleLarge),
                const SizedBox(height: BelloraSpacing.sm),
              ],
              Text(block.body, style: text.bodyLarge),
              const SizedBox(height: BelloraSpacing.md),
            ],
          Text(
            '18 December 2026. These words describe the app as it works today.',
            style: text.bodySmall?.copyWith(
              color: BelloraColors.of(context).textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalBlock {
  const _LegalBlock(this.body, {this.heading});

  final String? heading;
  final String body;
}

class _LegalDoc {
  const _LegalDoc(this.title, this.blocks);

  final String title;
  final List<_LegalBlock> blocks;
}

const _docs = {
  'privacy': _LegalDoc('Privacy notice', [
    _LegalBlock(
      'Bellora is a waitlist for adults who want a long-term relationship. This notice says what the app keeps today, who can see it, and how you can remove it.',
    ),
    _LegalBlock(
      'We do not run ads, and we do not sell your answers or your email. There is no ad tracker in the app.',
      heading: 'The promise',
    ),
    _LegalBlock(
      'When you continue with Google, we receive the email address and the account id Google gives us. When you submit the application, we store your answers, one photo, and the time you sent them. Until you submit, a draft can stay on this phone. Signing out clears that draft.',
      heading: 'What we keep',
    ),
    _LegalBlock(
      'We do not ask for a phone number in this version. There is no liveness check. We do not take payment. We do not ask about caste or community. Your city is whatever you type in the application. We do not collect a precise location.',
      heading: 'What we do not keep',
    ),
    _LegalBlock(
      'We keep the application so a person can read it and so you can hold a place on the waitlist. We use your date of birth to keep Bellora for adults. Each question says whether the answer is for a future profile, for matching, or only for the team. Your surname, and your income if you share it, stay with the team. They are not shown to other members, and income is not a match score and not a reason to turn you away. A past marriage and having children are not firm no’s. The photo is taken with the front camera and kept for the team, to filter fakes. It is not shown to other members while Bellora is waitlisting.',
      heading: 'Why',
    ),
    _LegalBlock(
      'Google handles sign-in and stores the application in Firebase, in Mumbai. The team that reads applications can see what you submitted, including the photo. Other members cannot see your application or your photo while Bellora is waitlisting. Introductions, chat, and profiles for other people are not open.',
      heading: 'Who can see it',
    ),
    _LegalBlock(
      'If you say you are under 18, we clear what you entered and do not keep an account. Bellora is only for people who are 18 or older.',
      heading: 'Age',
    ),
    _LegalBlock(
      'You can leave an answer blank when the question says it is optional. You can sign out, which clears the copy on this phone. Delete account, in Settings, removes the application we stored, the photo, and the Google sign-in for Bellora. Sending the application again overwrites the one we already have and replaces the photo.',
      heading: 'Your choices',
    ),
    _LegalBlock(
      'For a question about your data, or a complaint, write to Gaurav Sharma at thinkbrewin@gmail.com. You can also remove what we hold with Delete account in Settings.',
      heading: 'Contact',
    ),
  ]),
  'terms': _LegalDoc('Terms of Use', [
    _LegalBlock(
      'Bellora is a waitlist. You apply. A person reads the application. Introductions have not started. There is nothing to swipe, and nothing here is a match score.',
    ),
    _LegalBlock(
      'You must be 18 or older. If you are not, we clear what you entered and you cannot have an account. You sign in with Google. By continuing, you agree to these terms and the privacy notice.',
      heading: 'Who can join',
    ),
    _LegalBlock(
      'You write the application yourself, and you tell the truth. Do not put someone else’s phone number, email, or address in an answer. Do not pretend to be another person.',
      heading: 'Your application',
    ),
    _LegalBlock(
      'A place on the waitlist is not a promise of a match, a conversation, or acceptance. We can decline an application. We do not decline someone for caste, and we do not ask that question. We do not use income, a past marriage, or children as a hard filter.',
      heading: 'What we promise',
    ),
    _LegalBlock(
      'Do not harass anyone, scrape the app, or use it to advertise. Chat is not open. When it opens, the same rule will apply, and these terms will be updated.',
      heading: 'How to behave',
    ),
    _LegalBlock(
      'There is no fee today. If a joining fee starts, it will be asked only after you are accepted, and these terms will say so before you pay. We do not run ads, and we do not sell your data.',
      heading: 'Money and ads',
    ),
    _LegalBlock(
      'You can delete the account in Settings. That removes the application we stored and the sign-in. We can close an account that breaks these terms.',
      heading: 'Ending it',
    ),
    _LegalBlock(
      'These terms follow the laws of India. The app is a waitlist, offered as it works today. Complaints go to Gaurav Sharma at thinkbrewin@gmail.com.',
      heading: 'Law',
    ),
  ]),
  'rules': _LegalDoc('Community rules', [
    _LegalBlock(
      'Introductions have not started, so there is no community to moderate yet. When they do, the rules for how people treat one another will be published here. Until then, complaints go to Gaurav Sharma at thinkbrewin@gmail.com.',
    ),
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
