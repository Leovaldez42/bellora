import 'package:bellora/app.dart';
import 'package:bellora/screens/welcome_flow.dart';
import 'package:bellora/state/app_controller.dart';
import 'package:bellora/storage/local_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('welcome explains the idea and opens sign-up', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppController(LocalStore());
    addTearDown(controller.dispose);
    await controller.load();
    await tester.pumpWidget(BelloraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('No swiping.'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(WelcomeScreen),
        matching: find.text('No ads. No selling data. Ever.'),
      ),
      findsOneWidget,
    );

    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}
