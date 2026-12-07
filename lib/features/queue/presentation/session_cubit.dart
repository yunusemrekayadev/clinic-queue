import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/clinic.dart';
import '../domain/clinic_repository.dart';

class SessionState {
  const SessionState({
    this.session,
    this.loading = true,
    this.working = false,
    this.issue,
    this.streamFailed = false,
    this.signOutFailed = false,
  });
  final ClinicSession? session;
  final bool loading;
  final bool working;
  final bool streamFailed;
  final bool signOutFailed;
  final ClinicIssue? issue;
}

class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this.repository) : super(const SessionState()) {
    connect();
  }
  final ClinicRepository repository;
  StreamSubscription<ClinicResult<ClinicSession?>>? _subscription;

  Future<void> connect() async {
    emit(const SessionState());
    await _subscription?.cancel();
    if (isClosed) return;
    _subscription = repository.sessions().listen((event) {
      switch (event) {
        case ClinicSuccess(:final value):
          emit(
            SessionState(
              session: value,
              loading: false,
              working: state.working,
            ),
          );
        case ClinicFailure(:final issue):
          emit(SessionState(loading: false, issue: issue, streamFailed: true));
      }
    });
  }

  Future<void> demo(ClinicRole role) =>
      _action(() => repository.openDemo(role));
  Future<void> signIn(String email, String password) =>
      _action(() => repository.signIn(email, password));
  Future<void> signOut() => _action(repository.signOut, signingOut: true);

  Future<void> _action(
    Future<ClinicResult<void>> Function() operation, {
    bool signingOut = false,
  }) async {
    if (state.working) return;
    emit(SessionState(session: state.session, loading: false, working: true));
    final result = await operation();
    if (isClosed || state.streamFailed) return;
    final issue = result is ClinicFailure<void> ? result.issue : null;
    emit(
      SessionState(
        session: state.session,
        loading: false,
        issue: issue,
        signOutFailed: signingOut && issue != null,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
