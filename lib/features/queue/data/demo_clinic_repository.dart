import 'dart:async';

import '../domain/clinic.dart';
import '../domain/clinic_repository.dart';

class DemoClinicRepository implements ClinicRepository {
  DemoClinicRepository({DateTime Function()? clock, List<QueueTicket>? tickets})
    : _clock = clock ?? DateTime.now,
      _tickets = [...(tickets ?? _sampleTickets)];

  static const patientId = 'demo-patient';
  static const _sampleTickets = [
    QueueTicket(
      id: patientId,
      number: 12,
      status: TicketStatus.waiting,
      revision: 0,
      updatedAt: null,
    ),
    QueueTicket(
      id: 'demo-13',
      number: 13,
      status: TicketStatus.waiting,
      revision: 0,
      updatedAt: null,
    ),
    QueueTicket(
      id: 'demo-14',
      number: 14,
      status: TicketStatus.deferred,
      revision: 1,
      updatedAt: null,
    ),
  ];

  final DateTime Function() _clock;
  final List<QueueTicket> _tickets;
  final _sessionChanges = StreamController<ClinicSession?>.broadcast();
  final _ticketChanges = StreamController<void>.broadcast();
  ClinicSession? _session;

  @override
  bool get isDemo => true;

  @override
  Stream<ClinicResult<ClinicSession?>> sessions() => Stream.multi((sink) {
    final subscription = _sessionChanges.stream.listen(
      (session) => sink.add(ClinicSuccess(session)),
    );
    sink.onCancel = subscription.cancel;
    sink.add(ClinicSuccess(_session));
  });

  @override
  Future<ClinicResult<void>> openDemo(ClinicRole role) async {
    _session = ClinicSession(
      role == ClinicRole.patient ? patientId : 'demo-staff',
      role,
    );
    _sessionChanges.add(_session);
    return const ClinicSuccess(null);
  }

  @override
  Future<ClinicResult<void>> signIn(String email, String password) async =>
      const ClinicFailure(ClinicIssue.credentials);

  @override
  Future<ClinicResult<void>> signOut() async {
    _session = null;
    _sessionChanges.add(null);
    return const ClinicSuccess(null);
  }

  @override
  Stream<ClinicResult<QueueSnapshot>> watch(ClinicSession session) =>
      Stream.multi((sink) {
        void publish() {
          if (!identical(session, _session)) {
            sink.add(const ClinicFailure(ClinicIssue.access));
            return;
          }
          final visible =
              _tickets
                  .where(
                    (ticket) => session.role == ClinicRole.staff
                        ? ticket.status != TicketStatus.completed
                        : ticket.id == session.userId,
                  )
                  .toList()
                ..sort((a, b) => a.number.compareTo(b.number));
          sink.add(
            ClinicSuccess(
              QueueSnapshot(List.unmodifiable(visible), cached: false),
            ),
          );
        }

        final changes = _ticketChanges.stream.listen((_) => publish());
        final access = _sessionChanges.stream.listen((_) => publish());
        sink.onCancel = () async {
          await changes.cancel();
          await access.cancel();
        };
        publish();
      });

  @override
  Future<ClinicResult<void>> transition(
    ClinicSession session,
    QueueTicket seen,
    TicketStatus next,
  ) async {
    if (!identical(session, _session) || session.role != ClinicRole.staff) {
      return const ClinicFailure(ClinicIssue.access);
    }
    final index = _tickets.indexWhere((item) => item.id == seen.id);
    if (index < 0) return const ClinicFailure(ClinicIssue.stale);
    final current = _tickets[index];
    if (current.revision != seen.revision || !current.status.canBecome(next)) {
      return const ClinicFailure(ClinicIssue.stale);
    }
    _tickets[index] = current.advance(next, _clock());
    _ticketChanges.add(null);
    return const ClinicSuccess(null);
  }

  Future<void> close() async {
    await _sessionChanges.close();
    await _ticketChanges.close();
  }
}
