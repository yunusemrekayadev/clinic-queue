import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/clinic.dart';
import '../domain/clinic_repository.dart';

class QueueState {
  const QueueState({
    this.snapshot,
    this.readIssue,
    this.writeIssue,
    this.saving = false,
    this.loading = true,
  });
  final QueueSnapshot? snapshot;
  final ClinicIssue? readIssue;
  final ClinicIssue? writeIssue;
  final bool saving;
  final bool loading;
}

class QueueCubit extends Cubit<QueueState> {
  QueueCubit(this.repository, this.session) : super(const QueueState()) {
    reload();
  }
  final ClinicRepository repository;
  final ClinicSession session;
  StreamSubscription<ClinicResult<QueueSnapshot>>? _subscription;

  Future<void> reload() async {
    if (state.saving) return;
    emit(const QueueState());
    await _subscription?.cancel();
    if (isClosed) return;
    _subscription = repository.watch(session).listen((event) {
      switch (event) {
        case ClinicSuccess(:final value):
          emit(
            QueueState(
              snapshot: value,
              saving: state.saving,
              loading: false,
              writeIssue: state.writeIssue,
            ),
          );
        case ClinicFailure(:final issue):
          emit(
            QueueState(readIssue: issue, saving: state.saving, loading: false),
          );
      }
    });
  }

  Future<void> advance(QueueTicket ticket, TicketStatus next) async {
    if (state.saving ||
        session.role != ClinicRole.staff ||
        state.snapshot?.cached != false) {
      return;
    }
    emit(QueueState(snapshot: state.snapshot, saving: true, loading: false));
    final result = await repository.transition(session, ticket, next);
    if (isClosed) return;
    emit(
      QueueState(
        snapshot: state.snapshot,
        loading: false,
        readIssue: state.readIssue,
        writeIssue: result is ClinicFailure<void> ? result.issue : null,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
