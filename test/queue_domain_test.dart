import 'package:clinic_queue/features/queue/data/demo_clinic_repository.dart';
import 'package:clinic_queue/features/queue/domain/clinic.dart';
import 'package:clinic_queue/features/queue/domain/clinic_repository.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ClinicSession> currentSession(DemoClinicRepository repo) async =>
    (await repo.sessions().first as ClinicSuccess<ClinicSession?>).value!;

Future<QueueSnapshot> queue(
  DemoClinicRepository repo,
  ClinicSession session,
) async =>
    (await repo.watch(session).first as ClinicSuccess<QueueSnapshot>).value;

void main() {
  test('only supported ticket transitions can occur', () {
    expect(TicketStatus.waiting.canBecome(TicketStatus.called), isTrue);
    expect(TicketStatus.waiting.canBecome(TicketStatus.completed), isFalse);
    expect(TicketStatus.called.canBecome(TicketStatus.deferred), isTrue);
    expect(TicketStatus.called.canBecome(TicketStatus.completed), isTrue);
    expect(TicketStatus.deferred.canBecome(TicketStatus.called), isTrue);
    expect(TicketStatus.deferred.canBecome(TicketStatus.waiting), isFalse);
    expect(TicketStatus.values.any(TicketStatus.completed.canBecome), isFalse);
  });

  test(
    'demo isolates patient tickets and invalidates an old staff session',
    () async {
      final repo = DemoClinicRepository();
      addTearDown(repo.close);
      await repo.openDemo(ClinicRole.staff);
      final staff = await currentSession(repo);
      final all = (await queue(repo, staff)).tickets;
      expect(all.map((entry) => entry.number), [12, 13, 14]);
      await repo.signOut();
      await repo.openDemo(ClinicRole.patient);
      final patient = await currentSession(repo);
      expect((await queue(repo, patient)).tickets.single.number, 12);
      expect(
        (await repo.transition(
          patient,
          all.first,
          TicketStatus.called,
        ) as ClinicFailure<void>).issue,
        ClinicIssue.access,
      );
      expect(
        (await repo.transition(
          staff,
          all.first,
          TicketStatus.called,
        ) as ClinicFailure<void>).issue,
        ClinicIssue.access,
      );
      expect(
        await repo.watch(staff).first,
        isA<ClinicFailure<QueueSnapshot>>(),
      );
    },
  );

  test('stale revisions lose the race and completed tickets disappear from staff view', () async {
    final stamp = DateTime.utc(2027, 4, 1, 9);
    final repo = DemoClinicRepository(clock: () => stamp);
    addTearDown(repo.close);
    await repo.openDemo(ClinicRole.staff);
    final staff = await currentSession(repo);
    final first = (await queue(repo, staff)).tickets.first;
    expect(
      await repo.transition(staff, first, TicketStatus.called),
      isA<ClinicSuccess<void>>(),
    );
    expect(
      (await repo.transition(
        staff,
        first,
        TicketStatus.called,
      ) as ClinicFailure<void>).issue,
      ClinicIssue.stale,
    );
    final called = (await queue(repo, staff)).tickets.first;
    expect(called.revision, 1);
    expect(called.updatedAt, stamp);
    expect(
      await repo.transition(staff, called, TicketStatus.completed),
      isA<ClinicSuccess<void>>(),
    );
    expect((await queue(repo, staff)).tickets.map((entry) => entry.number), [
      13,
      14,
    ]);
    await repo.signOut();
    await repo.openDemo(ClinicRole.patient);
    expect(
      (await queue(repo, await currentSession(repo))).tickets.single.status,
      TicketStatus.completed,
    );
  });
}
