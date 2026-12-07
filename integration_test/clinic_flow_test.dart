import 'package:clinic_queue/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<void> waitFor(WidgetTester tester, Finder target) async {
  final timer = Stopwatch()..start();
  while (target.evaluate().isEmpty &&
      timer.elapsed < const Duration(seconds: 18)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(target, findsOneWidget);
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await waitFor(tester, target.hitTestable());
  await tester.tap(target.hitTestable());
  await tester.pumpAndSettle();
}

Future<void> enterSession(
  WidgetTester tester,
  String address,
  String password,
) async {
  await waitFor(tester, find.text('Sign in'));
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), address);
  await tester.enterText(fields.at(1), password);
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tap(tester, find.text('Sign in'));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const mode = String.fromEnvironment('CLINIC_BACKEND', defaultValue: 'demo');
  if (mode == 'emulator') {
    testWidgets(
      'Firebase staff calls a ticket and the patient sees the authorized result',
      (tester) async {
        app.main();
        await enterSession(tester, 'staff@example.test', 'demo-staff-only');
        await waitFor(tester, find.text('Synced with desk'));
        await waitFor(tester, find.text('Ticket 12'));
        await tap(tester, find.text('Call').first);
        await waitFor(tester, find.text('Complete'));
        await tap(tester, find.text('Sign out'));
        await enterSession(tester, 'patient@example.test', 'demo-patient-only');
        await waitFor(tester, find.text('Ticket 12'));
        await waitFor(tester, find.text('Please go to the front desk.'));
        expect(find.text('Ticket 13'), findsNothing);
        expect(find.text('Complete'), findsNothing);
        await tap(tester, find.text('Sign out'));
        await waitFor(tester, find.text('Sign in'));
      },
    );
  } else {
    testWidgets('demo completes a ticket and shows the updated patient view', (
      tester,
    ) async {
      app.main();
      await waitFor(tester, find.text('Choose a demo view'));
      await tap(tester, find.text('Staff desk'));
      await waitFor(tester, find.text('Active tickets'));
      await tap(tester, find.text('Call').first);
      await waitFor(tester, find.text('Complete'));
      await tap(tester, find.text('Complete'));
      await tap(tester, find.text('Change view'));
      await tap(tester, find.text('Patient view'));
      await waitFor(tester, find.text('Completed'));
      expect(find.text('Ticket 12'), findsOneWidget);
      expect(find.text('Ticket 13'), findsNothing);
    });
  }
}
