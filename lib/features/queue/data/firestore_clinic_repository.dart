import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/clinic.dart';
import '../domain/clinic_repository.dart';

class FirestoreClinicRepository implements ClinicRepository {
  const FirestoreClinicRepository(this.auth, this.firestore);

  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  CollectionReference<Map<String, dynamic>> get _tickets =>
      firestore.collection('tickets');

  @override
  bool get isDemo => false;

  @override
  Stream<ClinicResult<ClinicSession?>> sessions() => _watch(
    auth.idTokenChanges().asyncMap((user) async {
      if (user == null) return null;
      final token = await user.getIdTokenResult();
      return ClinicSession(
        user.uid,
        token.claims?['queue_staff'] == true
            ? ClinicRole.staff
            : ClinicRole.patient,
      );
    }),
  );

  @override
  Future<ClinicResult<void>> signIn(String email, String password) =>
      _guard(() async {
        await auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      });

  @override
  Future<ClinicResult<void>> openDemo(ClinicRole role) async =>
      const ClinicFailure(ClinicIssue.access);

  @override
  Future<ClinicResult<void>> signOut() => _guard(auth.signOut);

  @override
  Stream<ClinicResult<QueueSnapshot>> watch(ClinicSession session) {
    if (session.role == ClinicRole.patient) {
      return _watch(
        _tickets
            .doc(session.userId)
            .snapshots(includeMetadataChanges: true)
            .map(
              (record) => QueueSnapshot(
                record.exists ? [_decode(record)] : [],
                cached: record.metadata.isFromCache,
              ),
            ),
      );
    }
    return _watch(
      _tickets
          .where('status', whereIn: ['waiting', 'called', 'deferred'])
          .orderBy('number')
          .limit(100)
          .snapshots(includeMetadataChanges: true)
          .map(
            (batch) => QueueSnapshot(
              List.unmodifiable(batch.docs.map(_decode)),
              cached: batch.metadata.isFromCache,
            ),
          ),
    );
  }

  @override
  Future<ClinicResult<void>> transition(
    ClinicSession session,
    QueueTicket seen,
    TicketStatus next,
  ) => _guard(() async {
    if (session.role != ClinicRole.staff ||
        auth.currentUser?.uid != session.userId) {
      throw const ClinicException(ClinicIssue.access);
    }
    final document = _tickets.doc(seen.id);
    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(document);
      if (!snapshot.exists) throw const ClinicException(ClinicIssue.stale);
      final valid = _decode(snapshot);
      if (valid.revision != seen.revision || !valid.status.canBecome(next)) {
        throw const ClinicException(ClinicIssue.stale);
      }
      transaction.update(document, {
        'status': next.name,
        'revision': valid.revision + 1,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  });

  QueueTicket _decode(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    if (snapshot.data()
        case {
          'number': final int number,
          'status': final String status,
          'revision': final int revision,
          'updatedAt': final Timestamp? timestamp,
        }
        when number > 0 && revision >= 0) {
      final phase = TicketStatus.values
          .where((value) => value.name == status)
          .firstOrNull;
      if (phase != null) {
        return QueueTicket(
          id: snapshot.id,
          number: number,
          status: phase,
          revision: revision,
          updatedAt: timestamp?.toDate(),
        );
      }
    }
    throw const ClinicException(ClinicIssue.storage);
  }

  Stream<ClinicResult<T>> _watch<T>(Stream<T> source) async* {
    try {
      await for (final value in source) {
        yield ClinicSuccess(value);
      }
    } on Exception catch (error) {
      yield ClinicFailure(_issue(error));
    }
  }

  Future<ClinicResult<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return ClinicSuccess(await call());
    } on Exception catch (error) {
      return ClinicFailure(_issue(error));
    }
  }

  ClinicIssue _issue(Exception error) => switch (error) {
    ClinicException(:final issue) => issue,
    FirebaseException(
      code: 'invalid-credential' ||
          'wrong-password' ||
          'invalid-email' ||
          'user-not-found',
    ) =>
      ClinicIssue.credentials,
    FirebaseException(
      code: 'permission-denied' || 'unauthenticated' || 'user-disabled',
    ) =>
      ClinicIssue.access,
    FirebaseException(
      code: 'unavailable' || 'network-request-failed' || 'deadline-exceeded',
    ) =>
      ClinicIssue.unavailable,
    _ => ClinicIssue.storage,
  };
}
