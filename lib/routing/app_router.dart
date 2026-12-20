import 'package:bellora/questionnaire/apply_screen.dart';
import 'package:bellora/routing/redirect.dart';
import 'package:bellora/screens/member_shell.dart';
import 'package:bellora/screens/sign_up_flow.dart';
import 'package:bellora/screens/welcome_flow.dart';
import 'package:bellora/state/app_controller.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _tabDuration = Duration(milliseconds: 240);

double _splitFade(double t, double start, double end, Curve curve) {
  if (t <= start) return curve.transform(0);
  if (t >= end) return curve.transform(1);
  return curve.transform((t - start) / (end - start));
}

Page<void> _tabPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: _tabDuration,
    reverseTransitionDuration: _tabDuration,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final incoming = _splitFade(animation.value, 0.5, 1, Curves.easeOut);
      final outgoing =
          1 - _splitFade(secondaryAnimation.value, 0, 0.5, Curves.easeIn);
      return Opacity(opacity: incoming * outgoing, child: child);
    },
  );
}

GoRouter buildRouter(AppController controller) {
  return GoRouter(
    initialLocation: loadingPath,
    refreshListenable: controller,
    redirect: (context, state) {
      return belloraRedirect(
        ready: controller.ready,
        hasError: controller.loadError != null,
        signedIn: controller.session != null,
        openApplication: controller.openApplication,
        location: state.uri.path,
        hasPendingEmail: controller.pendingEmail != null,
        hasPendingMethod: controller.pendingMethod != null,
      );
    },
    routes: [
      GoRoute(
        path: loadingPath,
        builder: (context, state) => LoadingScreen(controller: controller),
      ),
      GoRoute(
        path: welcomePath,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: founderPath,
        builder: (context, state) => const FounderNoteScreen(),
      ),
      GoRoute(path: whyPath, builder: (context, state) => const WhyScreen()),
      GoRoute(
        path: '/legal/:docId',
        builder: (context, state) {
          return LegalScreen(docId: state.pathParameters['docId'] ?? '');
        },
      ),
      GoRoute(
        path: signUpPath,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 420),
          reverseTransitionDuration: const Duration(milliseconds: 320),
          child: SignUpScreen(
            controller: controller,
            returning: state.uri.queryParameters['mode'] == 'sign-in',
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (MediaQuery.disableAnimationsOf(context)) return child;
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.02),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: emailCodePath,
        builder: (context, state) => EmailCodeScreen(controller: controller),
      ),
      GoRoute(
        path: consentPath,
        builder: (context, state) => ConsentScreen(controller: controller),
      ),
      GoRoute(
        path: underagePath,
        builder: (context, state) => const UnderageScreen(),
      ),
      GoRoute(
        path: applyPath,
        builder: (context, state) => ApplyScreen(controller: controller),
      ),
      GoRoute(
        path: settingsPath,
        builder: (context, state) => SettingsScreen(controller: controller),
      ),
      GoRoute(
        path: aboutPath,
        builder: (context, state) => const AboutScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => ShellScreen(child: child),
        routes: [
          GoRoute(
            path: homePath,
            pageBuilder: (context, state) {
              return _tabPage(state, HomeScreen(controller: controller));
            },
          ),
          GoRoute(
            path: chatsPath,
            pageBuilder: (context, state) {
              return _tabPage(state, const ChatsScreen());
            },
          ),
          GoRoute(
            path: profilePath,
            pageBuilder: (context, state) {
              return _tabPage(state, ProfileScreen(controller: controller));
            },
          ),
        ],
      ),
    ],
  );
}
