import 'package:bellora/auth/google_account.dart';
import 'package:bellora/config/questionnaire_config.dart';
import 'package:bellora/format/in_date.dart';
import 'package:bellora/questionnaire/answers.dart';
import 'package:bellora/routing/redirect.dart';
import 'package:bellora/state/app_controller.dart';
import 'package:bellora/theme/bellora_colors.dart';
import 'package:bellora/theme/bellora_spacing.dart';
import 'package:bellora/widgets/bellora_widgets.dart';
import 'package:bellora/widgets/meeting_rings.dart';
import 'package:bellora/widgets/reveal.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = BelloraColors.of(context);
    final location = GoRouterState.of(context).uri.path;
    final index = location.startsWith(chatsPath)
        ? 1
        : location.startsWith(profilePath)
        ? 2
        : 0;
    return Scaffold(
      backgroundColor: colors.bg,
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        backgroundColor: colors.surface,
        surfaceTintColor: const Color(0x00000000),
        indicatorColor: colors.accentTint,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chats',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
        onDestinationSelected: (value) {
          context.go(const [homePath, chatsPath, profilePath][value]);
        },
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final config = controller.config;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: BelloraSpacing.maxWidth,
              ),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  BelloraSpacing.screen,
                  24,
                  BelloraSpacing.screen,
                  32 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  const Reveal(child: BelloraWordmark(size: 30)),
                  const SizedBox(height: BelloraSpacing.lg),
                  const Reveal(
                    delay: Duration(milliseconds: 90),
                    child: MeetingRings(),
                  ),
                  const SizedBox(height: BelloraSpacing.lg),
                  Reveal(
                    delay: const Duration(milliseconds: 180),
                    child: EmptyState(
                      label: 'Introductions, with care',
                      title: _onWaitlist
                          ? "You're on the list."
                          : 'Someone worth meeting is worth waiting for.',
                      body: _onWaitlist
                          ? 'Thank you for applying. A person on our team reads every application. When your introduction is ready, it will appear here.'
                          : 'Bellora introduces people one thoughtful match at a time. Tell us about yourself, and a person on our team will read it.',
                    ),
                  ),
                  const SizedBox(height: BelloraSpacing.xl),
                  if (config != null)
                    Reveal(
                      delay: const Duration(milliseconds: 300),
                      child: _applicationCard(context, config),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  bool get _onWaitlist =>
      controller.session?.uid != null &&
      controller.draft.submittedAt != null &&
      draftHasContent(controller.draft.answers);

  Widget _applicationCard(BuildContext context, QuestionnaireConfig config) {
    final draft = controller.draft;
    final text = Theme.of(context).textTheme;
    final next = firstUnansweredIndex(config, draft.answers);
    final started = draftHasContent(draft.answers);
    final complete = started && next == null && draft.photoPath != null;
    final question = next == null ? null : config.questions[next];
    final saved = started ? draft.updatedAt : null;
    final String body;
    final String action;
    if (!started) {
      body =
          'About ${config.estimatedMinutes} minutes, mostly taps. Sending it puts you on the list.';
      action = 'Start application';
    } else if (complete && _onWaitlist) {
      body = 'Your application is with our team. The photo stays with the team and is not shown to other members.';
      action = 'Review answers';
    } else if (complete) {
      body =
          'Your application is ready to send. That is what joins the waitlist.';
      action = 'Review answers';
    } else if (started && next == null) {
      body = 'The questions are done. One photo for the team is still needed.';
      action = 'Continue';
    } else {
      body =
          'Section ${question!.sectionNumber} of ${question.sectionCount}, ${question.sectionTitle}.';
      action = 'Continue';
    }
    return QuietPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your application', style: text.titleLarge),
          const SizedBox(height: BelloraSpacing.xs),
          Text(body, style: text.bodyLarge),
          if (saved != null) ...[
            const SizedBox(height: BelloraSpacing.xs),
            Text(
              'Last saved ${formatInDate(saved.toLocal())}.',
              style: text.bodySmall?.copyWith(
                color: BelloraColors.of(context).textSecondary,
              ),
            ),
          ],
          if (started && !_onWaitlist) ...[
            const SizedBox(height: BelloraSpacing.sm),
            _ApplicationProgress(config: config, answers: draft.answers),
          ],
          const SizedBox(height: BelloraSpacing.md),
          PressScale(
            child: BelloraPrimaryButton(
              label: action,
              onPressed: () => context.go(applyPath),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplicationProgress extends StatelessWidget {
  const _ApplicationProgress({required this.config, required this.answers});

  final QuestionnaireConfig config;
  final Map<String, dynamic> answers;

  @override
  Widget build(BuildContext context) {
    final colors = BelloraColors.of(context);
    final total = config.questions.length;
    final done = config.questions
        .where((q) => isAnswered(q, answers[q.id]))
        .length;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: '$done of $total questions answered',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: total == 0 ? 0 : done / total),
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => LinearProgressIndicator(
            value: value,
            minHeight: 2,
            backgroundColor: colors.hairline,
            color: colors.gold,
          ),
        ),
      ),
    );
  }
}

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = BelloraColors.of(context);
    return ColoredBox(
      color: colors.bg,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: BelloraSpacing.maxWidth,
            ),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                BelloraSpacing.screen,
                24,
                BelloraSpacing.screen,
                32 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                Text('Chats', style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: BelloraSpacing.xl),
                const EmptyState(
                  title: 'No chats while Bellora is waitlisting.',
                  body: 'A conversation can start only after introductions do, and introductions have not started.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BelloraColors.of(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final name =
            profileFirstName(controller.draft.answers) ?? 'Your profile';
        final email = controller.session?.email;
        final method = controller.session?.method;
        return SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: BelloraSpacing.maxWidth,
              ),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  BelloraSpacing.screen,
                  24,
                  BelloraSpacing.screen,
                  32 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  Text(name, style: text.headlineLarge),
                  const SizedBox(height: BelloraSpacing.xs),
                  Text(
                    _profileStatus(controller),
                    style: text.bodyLarge?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  if (email != null) ...[
                    const SizedBox(height: BelloraSpacing.xs),
                    Text(email, style: text.bodyMedium),
                  ] else if (method == 'google') ...[
                    const SizedBox(height: BelloraSpacing.xs),
                    Text(
                      'Sign in with Google to send your application.',
                      style: text.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: BelloraSpacing.lg),
                  _row(context, 'Application', () => context.go(applyPath)),
                  _row(
                    context,
                    'Founder note',
                    () => context.push(founderPath),
                  ),
                  _row(context, 'Settings', () => context.push(settingsPath)),
                  _row(context, 'About', () => context.push(aboutPath)),
                  _row(context, 'Sign out', () => _signOut(context)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _row(BuildContext context, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: BelloraSpacing.minTarget,
          ),
          alignment: Alignment.centerLeft,
          child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Sign out'),
          content: const Text(
            'Sign out of this phone? The application on this phone is cleared.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Sign out'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await controller.signOut();
    }
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final colors = BelloraColors.of(context);
        final mode = controller.themeMode;
        return BelloraPage(
          onBack: () => context.pop(),
          child: ListView(
            children: [
              const SizedBox(height: BelloraSpacing.md),
              Text(
                'Settings',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: BelloraSpacing.lg),
              if (controller.session?.email != null) ...[
                Text(
                  controller.session!.email!,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: BelloraSpacing.lg),
              ],
              PopupMenuButton<ThemeMode>(
                initialValue: mode,
                onSelected: controller.setThemeMode,
                itemBuilder: (context) {
                  return const [
                    PopupMenuItem(
                      value: ThemeMode.system,
                      child: Text('System'),
                    ),
                    PopupMenuItem(value: ThemeMode.light, child: Text('Light')),
                    PopupMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                  ];
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: BelloraSpacing.minTarget,
                    ),
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Appearance',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                        Text(
                          _themeLabel(mode),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _settingsRow(context, 'Sign out', () => _signOut(context)),
              _settingsRow(
                context,
                'Delete account',
                () => _deleteAccount(context),
                danger: true,
              ),
              _settingsRow(
                context,
                'Privacy notice',
                () => context.push('/legal/privacy'),
              ),
              _settingsRow(
                context,
                'Terms of Use',
                () => context.push('/legal/terms'),
              ),
              _settingsRow(context, 'About', () => context.push(aboutPath)),
              _settingsRow(
                context,
                'Founder note',
                () => context.push(founderPath),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _settingsRow(
    BuildContext context,
    String label,
    VoidCallback onTap, {
    bool danger = false,
  }) {
    final colors = BelloraColors.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: BelloraSpacing.minTarget,
          ),
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: danger ? colors.error : null),
          ),
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Sign out'),
          content: const Text(
            'Sign out of this phone? The application on this phone is cleared.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Sign out'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await controller.signOut();
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final hasAccount = controller.session?.uid != null;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete account'),
          content: Text(
            hasAccount
                ? 'This removes your application and photo from Bellora and clears the answers on this phone.'
                : 'This clears the application saved on this phone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await controller.deleteAccount();
    } on FirebaseAuthException catch (error) {
      if (error.code != 'requires-recent-login' || !context.mounted) {
        if (context.mounted) {
          await _deleteFailed(context);
        }
        return;
      }
      final account = await signInWithGoogle();
      if (account == null || !context.mounted) return;
      await controller.attachGoogle(uid: account.uid, email: account.email);
      try {
        await controller.deleteAccount();
      } catch (_) {
        if (context.mounted) await _deleteFailed(context);
      }
    } catch (_) {
      if (context.mounted) await _deleteFailed(context);
    }
  }

  Future<void> _deleteFailed(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Could not delete'),
          content: const Text(
            'The account is still there. Check the connection and try again.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}

String _profileStatus(AppController controller) {
  final draft = controller.draft;
  final started = draftHasContent(draft.answers);
  final onList =
      controller.session?.uid != null && draft.submittedAt != null && started;
  if (onList) return 'On the waitlist.';
  if (started) return 'Application in progress.';
  return 'Not on the waitlist yet.';
}

String _themeLabel(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.system => 'System',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BelloraColors.of(context);
    return BelloraPage(
      onBack: () => context.pop(),
      child: ListView(
        children: [
          const SizedBox(height: BelloraSpacing.md),
          const BelloraWordmark(),
          const SizedBox(height: BelloraSpacing.lg),
          Text(
            'Fewer people, better introductions, and a team that stands behind them.',
            style: text.bodyLarge,
          ),
          const SizedBox(height: BelloraSpacing.lg),
          Text('How it works', style: text.titleLarge),
          const SizedBox(height: BelloraSpacing.sm),
          Text('You apply in the app.', style: text.bodyLarge),
          Text(
            'Bellora is waitlisting. Introductions have not started.',
            style: text.bodyLarge,
          ),
          Text('A real person reads your application.', style: text.bodyLarge),
          Text(
            'You meet one hand-picked match, and a short list.',
            style: text.bodyLarge,
          ),
          const SizedBox(height: BelloraSpacing.lg),
          Text('No ads. No selling data. Ever.', style: text.titleLarge),
          const SizedBox(height: BelloraSpacing.sm),
          Text(
            'Questions and complaints: Gaurav Sharma, thinkbrewin@gmail.com.',
            style: text.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: BelloraSpacing.lg),
          TextButton(
            onPressed: () => context.push(founderPath),
            child: const Text('Founder note'),
          ),
          Text(
            'Sign in with Google sends the application. Deleting the account removes it.',
            style: text.bodySmall?.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
