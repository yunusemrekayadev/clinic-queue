enum ClinicRole { patient, staff }

enum TicketStatus {
  waiting,
  called,
  deferred,
  completed;

  bool canBecome(TicketStatus target) => switch (this) {
    waiting || deferred => target == called,
    called => target == deferred || target == completed,
    completed => false,
  };
}

class ClinicSession {
  const ClinicSession(this.userId, this.role);
  final String userId;
  final ClinicRole role;
}

class QueueTicket {
  const QueueTicket({
    required this.id,
    required this.number,
    required this.status,
    required this.revision,
    required this.updatedAt,
  });

  final String id;
  final int number;
  final TicketStatus status;
  final int revision;
  final DateTime? updatedAt;

  QueueTicket advance(TicketStatus next, DateTime now) => QueueTicket(
    id: id,
    number: number,
    status: next,
    revision: revision + 1,
    updatedAt: now,
  );
}

class QueueSnapshot {
  const QueueSnapshot(this.tickets, {required this.cached});
  final List<QueueTicket> tickets;
  final bool cached;
}
