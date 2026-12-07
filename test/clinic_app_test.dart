import 'package:clinic_queue/clinic_app.dart';
import 'package:clinic_queue/core/bootstrap.dart';
import 'package:clinic_queue/core/preferences.dart';
import 'package:clinic_queue/features/queue/data/demo_clinic_repository.dart';
import 'package:clinic_queue/features/queue/domain/clinic.dart';
import 'package:clinic_queue/features/queue/domain/clinic_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target.hitTestable());
  await tester.pumpAndSettle();
}

Future<void> start(WidgetTester tester, ClinicRepository repository) async {
  await tester.pumpWidget(
    ClinicApp(services: clinicServices(repository, const Preferences(null))),
  );
  await tester.pumpAndSettle();
}

class _CachedClinic extends DemoClinicRepository {
  _CachedClinic(this.role);
  final ClinicRole role;
  @override
  bool get isDemo => false;
  @override
  Stream<ClinicResult<ClinicSession?>> sessions() async* {
    yield ClinicSuccess(ClinicSession('cache-fixture', role));
  }

  @override
  Stream<ClinicResult<QueueSnapshot>> watch(ClinicSession session) async* {
    yield const ClinicSuccess(
      QueueSnapshot([
        QueueTicket(
          id: 'cache-fixture',
          number: 4,
          status: TicketStatus.called,
          revision: 1,
          updatedAt: null,
        ),
      ], cached: true),
    );
  }
}

void main() {
  testWidgets(
    'staff calls and defers a ticket and the patient sees only their ticket',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 680));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = DemoClinicRepository();
      addTearDown(repo.close);
      await start(tester, repo);
      await tap(tester, find.text('Staff desk'));
      await tap(tester, find.text('Call').first);
      await tap(tester, find.text('Defer'));
      expect(find.text('Call again'), findsWidgets);
      await tap(tester, find.text('Change view'));
      await tap(tester, find.text('Patient view'));
      expect(find.text('Ticket 12'), findsOneWidget);
      expect(find.text('Deferred'), findsOneWidget);
      expect(find.text('Ticket 13'), findsNothing);
      expect(find.text('Call again'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('a cached called ticket omits the walk-to-desk prompt', (
    tester,
  ) async {
    final repository = _CachedClinic(ClinicRole.patient);
    addTearDown(repository.close);
    await start(tester, repository);
    expect(find.textContaining('Cached data'), findsOneWidget);
    expect(find.text('Ticket 4'), findsOneWidget);
    expect(find.text('Called'), findsOneWidget);
    expect(find.text('Please go to the front desk.'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('staff mutations are disabled when showing a cached snapshot', (
    tester,
  ) async {
    final repository = _CachedClinic(ClinicRole.staff);
    addTearDown(repository.close);
    await start(tester, repository);
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Complete'),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Defer'))
          .onPressed,
      isNull,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'settings switch languages and support explicit dark and light themes',
    (tester) async {
      final repo = DemoClinicRepository();
      addTearDown(repo.close);
      await start(tester, repo);
      await tap(tester, find.byTooltip('Settings'));
      await tap(tester, find.text('Dark'));
      await tap(tester, find.text('Türkçe'));
      final title = find.text('Ayarlar');
      expect(title, findsOneWidget);
      expect(Theme.of(tester.element(title)).brightness, Brightness.dark);
      await tap(tester, find.text('English'));
      await tap(tester, find.text('Light'));
      expect(
        Theme.of(tester.element(find.text('Appearance'))).brightness,
        Brightness.light,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
