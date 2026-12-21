import 'package:bellora/app.dart';
import 'package:bellora/screens/member_shell.dart';
import 'package:bellora/screens/welcome_flow.dart';
import 'package:bellora/state/app_controller.dart';
import 'package:bellora/storage/local_store.dart';
import 'package:bellora/theme/bellora_spacing.dart';
import 'package:bellora/theme/bellora_theme.dart';
import 'package:bellora/widgets/bellora_widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(rootBundle.clear);

  testWidgets('welcome explains the idea and opens sign-up', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppController(LocalStore());
    addTearDown(controller.dispose);
    await controller.load();
    await tester.pumpWidget(BelloraApp(controller: controller));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('One introduction, chosen with care.'), findsOneWidget);
    expect(find.text('No swiping.'), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.descendant(
        of: find.byType(WelcomeScreen),
        matching: find.text('No ads. No selling data. Ever.'),
      ),
      findsOneWidget,
    );

    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Get started'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(
      find.text('Already applied? Sign in with the same Google account.'),
      findsOneWidget,
    );
  });

  testWidgets('a long button label stays visible at twice the text size', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildBelloraTheme(Brightness.light),
        home: const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Center(
            child: SizedBox(
              width: 327,
              child: BelloraPrimaryButton(
                label: 'I already have an account',
                onPressed: _noop,
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('I already have an account'), findsOneWidget);
    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThan(BelloraSpacing.buttonHeight),
    );
  });

  testWidgets('home shows at once with reduced motion', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppController(LocalStore());
    addTearDown(controller.dispose);
    await controller.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildBelloraTheme(Brightness.light),
        home: Builder(
          builder: (context) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: HomeScreen(controller: controller),
            );
          },
        ),
      ),
    );
    await tester.pump();
    expect(
      find.text('Someone worth meeting is worth waiting for.'),
      findsOneWidget,
    );
    expect(find.text('INTRODUCTIONS, WITH CARE'), findsOneWidget);
    expect(find.text('Start application'), findsOneWidget);
  });

  testWidgets('welcome shows at once with reduced motion', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppController(LocalStore());
    addTearDown(controller.dispose);
    await controller.load();
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(BelloraApp(controller: controller));
    await tester.pump();
    expect(find.text('One introduction, chosen with care.'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Meet someone worth meeting.'), findsOneWidget);
  });
}

void _noop() {}
