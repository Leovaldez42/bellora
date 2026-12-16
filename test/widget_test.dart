import 'package:bellora/app.dart';
import 'package:bellora/state/app_controller.dart';
import 'package:bellora/storage/local_store.dart';
import 'package:flutter_test/flutter_test.dart';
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
    expect(find.text('No ads. No selling data. Ever.'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}
