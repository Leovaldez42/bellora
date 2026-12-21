import 'package:bellora/auth/google_account.dart';
import 'package:bellora/routing/redirect.dart';
import 'package:bellora/state/app_controller.dart';
import 'package:bellora/theme/bellora_colors.dart';
import 'package:bellora/theme/bellora_spacing.dart';
import 'package:bellora/widgets/bellora_widgets.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Email codes are not sent yet. Google is the only way to create an account.
const emailSignUpEnabled = false;

bool looksLikeEmail(String value) {
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    required this.controller,
    required this.returning,
  });

  final AppController controller;
  final bool returning;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _email = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _continueEmail() {
    final email = _email.text.trim();
    if (!looksLikeEmail(email)) {
      setState(() => _error = 'Enter an email address to continue.');
      return;
    }
    widget.controller.beginEmail(email);
    context.go(emailCodePath);
  }

  Future<void> _google() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final account = await signInWithGoogle();
      if (!mounted) return;
      if (account == null) {
        setState(() => _error = 'Google sign-in was closed. Try again.');
        return;
      }
      widget.controller.beginGoogle(uid: account.uid, email: account.email);
      context.go(consentPath);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = googleSignInFailure(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BelloraColors.of(context);
    return BelloraPage(
      onBack: () => context.go(welcomePath),
      footer: emailSignUpEnabled
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BelloraPrimaryButton(
                  label: 'Continue with email',
                  onPressed: _continueEmail,
                ),
                const SizedBox(height: BelloraSpacing.sm),
                BelloraSecondaryButton(
                  label: _busy ? 'Opening Google…' : 'Continue with Google',
                  onPressed: _busy ? null : _google,
                ),
              ],
            )
          : BelloraPrimaryButton(
              label: _busy ? 'Opening Google…' : 'Continue with Google',
              onPressed: _busy ? null : _google,
            ),
      child: ListView(
        children: [
          const SizedBox(height: BelloraSpacing.md),
          Text(
            widget.returning ? 'Welcome back' : 'Create your account',
            style: text.headlineLarge,
          ),
          const SizedBox(height: BelloraSpacing.sm),
          Text(
            'Continue with Google to send your application. A phone number is not asked here.',
            style: text.bodyLarge?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: BelloraSpacing.sm),
          Text(
            'Already applied? Sign in with the same Google account.',
            style: text.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          if (_error != null) ...[
            const SizedBox(height: BelloraSpacing.sm),
            Text(
              _error!,
              style: text.bodyMedium?.copyWith(color: colors.error),
            ),
          ],
          if (emailSignUpEnabled) ...[
            const SizedBox(height: BelloraSpacing.lg),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'Email'),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
          ],
          const SizedBox(height: BelloraSpacing.md),
          Wrap(
            children: [
              TextButton(
                onPressed: () => context.push('/legal/terms'),
                child: const Text('Terms of Use'),
              ),
              TextButton(
                onPressed: () => context.push('/legal/privacy'),
                child: const Text('Privacy notice'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class EmailCodeScreen extends StatefulWidget {
  const EmailCodeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<EmailCodeScreen> createState() => _EmailCodeScreenState();
}

class _EmailCodeScreenState extends State<EmailCodeScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BelloraColors.of(context);
    final email = widget.controller.pendingEmail ?? '';
    final ready = _code.text.trim().length == 6;
    return BelloraPage(
      onBack: () => context.go(signUpPath),
      footer: BelloraPrimaryButton(
        label: 'Continue',
        onPressed: ready ? () => context.go(consentPath) : null,
      ),
      child: ListView(
        children: [
          const SizedBox(height: BelloraSpacing.md),
          Text('Enter the code', style: text.headlineLarge),
          const SizedBox(height: BelloraSpacing.sm),
          Text(
            'A six-digit code would be emailed to $email. This preview does not send email. Any six digits will do.',
            style: text.bodyLarge?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: BelloraSpacing.lg),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Six-digit code',
              counterText: '',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: BelloraSpacing.sm),
          Text(
            'Resend is not available in this preview.',
            style: text.bodySmall?.copyWith(color: colors.textSecondary),
          ),
          TextButton(
            onPressed: () => context.go(signUpPath),
            child: const Text('Change email'),
          ),
        ],
      ),
    );
  }
}

class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _adult = false;
  bool _answers = false;
  bool _selfie = false;
  bool _notifications = false;
  bool _marketing = false;

  Future<void> _continue() async {
    await widget.controller.completeConsent(
      selfieConsent: _selfie,
      notificationConsent: _notifications,
      marketingConsent: _marketing,
    );
    if (!mounted) return;
    context.go(widget.controller.openApplication ? applyPath : homePath);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BelloraColors.of(context);
    final ready = _adult && _answers && _selfie && _notifications && _marketing;
    final email = widget.controller.pendingEmail;
    return BelloraPage(
      onBack: () => context.go(signUpPath),
      footer: BelloraPrimaryButton(
        label: 'Continue',
        onPressed: ready ? _continue : null,
      ),
      child: ListView(
        children: [
          const SizedBox(height: BelloraSpacing.md),
          Text('Before we begin', style: text.headlineLarge),
          const SizedBox(height: BelloraSpacing.sm),
          Text(
            email == null ? 'Signed in with Google.' : 'Signing up as $email.',
            style: text.bodyLarge?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: BelloraSpacing.md),
          Text(
            'Your answers are sent when you submit the application. The privacy notice and the terms say what we keep.',
            style: text.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: BelloraSpacing.md),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _adult,
            onChanged: (value) => setState(() => _adult = value ?? false),
            title: const Text('I am 18 or older.'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _answers,
            onChanged: (value) => setState(() => _answers = value ?? false),
            title: const Text(
              'Bellora may use my answers for review and matching.',
            ),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _selfie,
            onChanged: (value) => setState(() => _selfie = value ?? false),
            title: const Text(
              'I understand a selfie check will be asked later. It is not part of this form.',
            ),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _notifications,
            onChanged: (value) =>
                setState(() => _notifications = value ?? false),
            title: const Text('Send me service notifications.'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _marketing,
            onChanged: (value) => setState(() => _marketing = value ?? false),
            title: const Text(
              'Send me the occasional note about Bellora. This is separate from the service.',
            ),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          TextButton(
            onPressed: () async {
              await widget.controller.clearForUnderage();
              if (!context.mounted) return;
              context.go(underagePath);
            },
            child: const Text("I'm under 18"),
          ),
          Wrap(
            children: [
              TextButton(
                onPressed: () => context.push('/legal/terms'),
                child: const Text('Terms of Use'),
              ),
              TextButton(
                onPressed: () => context.push('/legal/privacy'),
                child: const Text('Privacy notice'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
