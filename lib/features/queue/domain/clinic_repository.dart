import 'clinic.dart';

enum ClinicIssue { credentials, access, unavailable, stale, storage }

sealed class ClinicResult<T> {
  const ClinicResult();
}

final class ClinicSuccess<T> extends ClinicResult<T> {
  const ClinicSuccess(this.value);
  final T value;
}

final class ClinicFailure<T> extends ClinicResult<T> {
  const ClinicFailure(this.issue);
  final ClinicIssue issue;
}

class ClinicException implements Exception {
  const ClinicException(this.issue);
  final ClinicIssue issue;
}

abstract interface class ClinicRepository {
  bool get isDemo;
  Stream<ClinicResult<ClinicSession?>> sessions();
  Future<ClinicResult<void>> signIn(String email, String password);
  Future<ClinicResult<void>> openDemo(ClinicRole role);
  Future<ClinicResult<void>> signOut();
  Stream<ClinicResult<QueueSnapshot>> watch(ClinicSession session);
  Future<ClinicResult<void>> transition(
    ClinicSession session,
    QueueTicket seen,
    TicketStatus next,
  );
}
